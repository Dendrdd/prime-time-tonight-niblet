# Prime Time Tonight

A Niblet app that shows **new episodes airing tonight in primetime** on the five major U.S. broadcast networks.

## What it does

- Lists first-run episodes airing tonight, sorted by start time.
- Shows the time, program title, network, and a clear **NEW** indicator.
- Uses the national U.S. network schedule, displayed in Central Time. Primetime is 7–10 PM Monday through Saturday and 6–10 PM Sunday.
- Covers ABC, CBS, NBC, FOX, and The CW.
- Automatically refreshes the listings each day.
- If no qualifying episodes are airing, shows a simple "No new shows tonight" message.

## What it deliberately leaves out

- Reruns and repeat airings
- Cable networks
- Streaming-only programs
- Movies
- News and sports programming

## Project status

The app uses the free [TVmaze API](https://www.tvmaze.com/api) without an account or API key. Listings on the display are filtered from TVmaze data under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). Times follow the national schedule. Local stations can change their lineups independently.

The included renderer tests cover listings, an empty evening, and an unavailable feed.

From this directory, use Niblet CLI v0.58.8 or newer on macOS or Linux:

```sh
niblet apps validate .
python3 test_preview.py --output /tmp/prime-time-previews
```

See [PROJECT_SPEC.md](PROJECT_SPEC.md) for the provider details and release workflow.
