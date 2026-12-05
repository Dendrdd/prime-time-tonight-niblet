load("http.star", "http")
load("render.star", "render")
load("time.star", "time")

ZONE = "America/Chicago"
NETWORKS = {"ABC": "ABC", "CBS": "CBS", "NBC": "NBC", "FOX": "FOX", "The CW": "CW"}
EXCLUDED_TYPES = ["News", "Sports"]
API = "https://api.tvmaze.com/schedule?country=US&date="

def get_list(date):
    response = http.get(API + date, ttl_seconds = 900)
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

    # The TVmaze schedule tracks premiere airings. Episode type describes format.
    for episode in airings:
        show = episode.get("show") or {}
        broadcaster = show.get("network") or {}
        network = NETWORKS.get(broadcaster.get("name"))
        country = broadcaster.get("country") or {}
        if not network or country.get("code") != "US" or episode.get("type") != "regular":
            continue
        if show.get("type") in EXCLUDED_TYPES or "Sports" in show.get("genres", []):
            continue
        title = (show.get("name") or "").strip()
        stamp = episode.get("airstamp") or ""
        if not title or not stamp:
            continue
        instant = time.parse_time(stamp)
        if lower <= instant.unix and instant.unix < upper:
            entries[(instant.unix, network, title)] = instant.in_location(ZONE).format("3:04")
    return [(entries[key], key[1], key[2]) for key in sorted(entries)]

def text(content, color = "#FFFFFF"):
    return render.Text(content = content, font = "5x8", color = color)

def credit():
    return text("tvmaze.com", "#95A8C1")

def message(first, second):
    return render.Column(children = [text("PRIMETIME", "#69DCCA"), text(first), text(second), credit()])

def card(entry):
    clock, network, title = entry
    return render.Column(cross_align = "start", children = [
        text(clock + " CT", "#69DCCA"),
        render.Marquee(width = 64, child = text(title)),
        text(network + "  NEW", "#EAC678"),
        credit(),
    ])

def main():
    now = time.now().in_location(ZONE)
    start, end = primetime(now)
    airings = get_list(now.format("2006-01-02"))
    screen = message("Listings", "unavailable")
    if airings != None:
        entries = schedule(airings, start, end)
        screen = message("No new shows", "tonight")
        if entries:
            screen = render.Animation(children = [card(entry) for entry in entries])
    return render.Root(child = screen, delay = 2400, max_age = 1200)
