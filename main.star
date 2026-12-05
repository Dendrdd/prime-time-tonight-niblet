load("http.star", "http")
load("render.star", "render")
load("schema.star", "schema")
load("time.star", "time")

ZONE = "America/Chicago"
LOCAL_CHANNELS = {"10.1": "NBC", "10.2": "CW", "10.3": "ABC", "12.1": "CBS", "12.3": "FOX"}
EXCLUDED_GENRES = ["news", "newsmagazine", "public affairs", "sports", "sports talk", "sports non-event"]
API = "https://data.tmsapi.com/v1.1/"

def get_schema():
    return schema.Schema(version = "1", fields = [
        schema.Text(id = "api_key", name = "Gracenote API key", desc = "Supplied by the app publisher.", icon = "key", secret = True),
    ])

def get_list(path, key, ttl):
    response = http.get(API + path + "&api_key=" + key, ttl_seconds = ttl)
    if response.status_code != 200:
        return None
    data = response.json()
    if type(data) != "list":
        return None
    return data

def primetime(now):
    date = now.format("2006-01-02")

    # The evening occurs after the overnight DST transition on either change day.
    offset = now.format("-07:00")
    if now.format("Monday") == "Sunday":
        # Noon UTC always falls after the transition and on the same Sunday here.
        offset = time.parse_time(date + "T12:00:00Z").in_location(ZONE).format("-07:00")
    start = "18:00" if now.format("Monday") == "Sunday" else "19:00"
    return date + "T" + start + ":00" + offset, date + "T22:00:00" + offset

def schedule(airings, start, end):
    lower = time.parse_time(start).unix
    upper = time.parse_time(end).unix
    entries = {}
    for airing in airings:
        station = airing.get("station") or {}
        network = LOCAL_CHANNELS.get(station.get("channel"))
        qualifiers = [value.lower() for value in airing.get("qualifiers", [])]
        if not network or "new" not in qualifiers or "repeat" in qualifiers or "rerun" in qualifiers or "encore" in qualifiers:
            continue
        program = airing.get("program") or {}
        if not program.get("tmsId", "").startswith("EP"):
            continue
        genres = [genre.lower() for genre in program.get("genres", [])]
        if not genres or any([genre in EXCLUDED_GENRES or genre.startswith("sports ") for genre in genres]):
            continue
        title = program.get("title", "").strip()
        stamp = airing.get("startTime", "")
        if not title or len(stamp) < 17:
            continue

        # OnConnect examples omit seconds when the timestamp is on a minute.
        if stamp.endswith("Z") and len(stamp) == 17:
            stamp = stamp[:-1] + ":00Z"
        instant = time.parse_time(stamp)
        if lower <= instant.unix and instant.unix < upper:
            entries[(instant.unix, network, title)] = instant.in_location(ZONE).format("3:04")
    return [(entries[key], key[1], key[2]) for key in sorted(entries)]

def text(content, color = "#FFFFFF"):
    return render.Text(content = content, font = "5x8", color = color)

def message(first, second):
    return render.Column(children = [text("PRIMETIME", "#69DCCA"), text(first), text(second)])

def card(entry):
    clock, network, title = entry
    return render.Column(cross_align = "start", children = [
        text(clock + " CT", "#69DCCA"),
        render.Marquee(width = 64, child = text(title)),
        text(network + "  NEW", "#EAC678"),
    ])

def main(config):
    now = time.now().in_location(ZONE)
    key = config.get("api_key", "")
    screen = message("Listings", "unavailable")
    if key and all([char in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789" for char in key.elems()]):
        lineups = get_list("lineups?country=USA&postalCode=75020", key, 86400)
        over_air = [row["lineupId"] for row in (lineups or []) if row.get("type", "").upper() == "OTA" and row.get("lineupId")]
        if len(over_air) == 1:
            start, end = primetime(now)
            query = "programs/newShowAirings?lineupId=" + over_air[0] + "&startDateTime=" + start + "&endDateTime=" + end
            airings = get_list(query, key, 900)
            if airings != None:
                entries = schedule(airings, start, end)
                screen = message("No new shows", "tonight")
                if entries:
                    screen = render.Animation(children = [card(entry) for entry in entries])
    return render.Root(child = screen, delay = 2400, max_age = 1200)
