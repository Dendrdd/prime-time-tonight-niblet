load("encoding/json.star", "json")
load("http.star", "http")
load("render.star", "render")
load("time.star", "time")

ZONE = "America/New_York"
NETWORKS = {"ABC": "ABC", "CBS": "CBS", "NBC": "NBC", "FOX": "FOX", "The CW": "CW"}
EXCLUDED_TYPES = ["News", "Sports"]
API = "https://api.tvmaze.com/schedule?country=US&date="

def get_list(date):
    response = http.get(API + date, ttl_seconds = 900)
    if response.status_code != 200:
        return None
    data = json.decode(response.body(), default = None)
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
    start = "19:00" if now.format("Monday") == "Sunday" else "20:00"
    return date + "T" + start + ":00" + offset, date + "T23:00:00" + offset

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

# Keep each title complete by wrapping it into 16-character pixel-font lines.
def title_lines(title):
    lines = []
    line = ""
    for word in title.split():
        if len(word) > 16:
            if line:
                lines.append(line)
                line = ""
            for i in range(0, len(word), 16):
                part = word[i:i + 16]
                if len(part) == 16:
                    lines.append(part)
                else:
                    line = part
        elif not line:
            line = word
        elif len(line) + 1 + len(word) <= 16:
            line += " " + word
        else:
            lines.append(line)
            line = word
    if line:
        lines.append(line)
    return lines

def small(content, color = "#FFFFFF"):
    return render.Text(content = content, font = "CG-pixel-3x5-mono", color = color)

def listing(entry):
    clock, network, title = entry
    children = [small(clock + " " + network + " NEW", "#69DCCA")]
    children.extend([small(line) for line in title_lines(title)])
    return render.Padding(
        pad = (0, 0, 0, 2),
        child = render.Column(cross_align = "start", children = children),
    )

def ticker_entries(entries):
    # Repeat the first two listings at the bottom so the start of the
    # next cycle appears before the animation returns to the top.
    if len(entries) > 1:
        return entries + entries[:2]
    return entries

def ticker(entries):
    rows = render.Column(
        cross_align = "start",
        children = [listing(entry) for entry in ticker_entries(entries)],
    )

    # Fixed credit/time-zone strip; listings scroll independently above it.
    if len(entries) == 1 and len(title_lines(entries[0][2])) <= 3:
        viewport = render.Box(width = 64, height = 26, child = rows)
    else:
        viewport = render.Box(
            width = 64,
            height = 26,
            child = render.Marquee(
                height = 26,
                scroll_direction = "vertical",
                offset_start = 0,
                offset_end = 0,
                child = rows,
            ),
        )
    return render.Column(
        cross_align = "center",
        children = [viewport, small("PM ET tvmaze.com", "#95A8C1")],
    )

def main():
    now = time.now().in_location(ZONE)
    start, end = primetime(now)
    airings = get_list(now.format("2006-01-02"))
    screen = message("Listings", "unavailable")
    if airings != None:
        entries = schedule(airings, start, end)
        screen = message("No new shows", "tonight")
        if entries:
            screen = ticker(entries)
    return render.Root(child = screen, delay = 110, max_age = 1200)
