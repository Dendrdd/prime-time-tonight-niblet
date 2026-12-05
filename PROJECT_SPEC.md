# Prime Time Tonight — Project Specification

## Product goal

A simple, glanceable Niblet program guide for **new primetime television episodes tonight**. It should answer three questions at a glance: what is new, what time does it start, and which broadcast network is showing it?

## Initial scope

- Networks: ABC, CBS, NBC, FOX, and The CW.
- Market/time zone: Denison, Texas; display all times in Central Time.
- Primetime starts at 7:00 PM Monday through Saturday and 6:00 PM Sunday, with a 10:00 PM cutoff for show starts. This follows the [Central Time industry window cited by the FCC](https://docs.fcc.gov/public/attachments/FCC-11-36A1_Rcd.pdf#page=129).
- Day: today's local broadcast schedule.
- Include only first-run/new episodes.
- Sort chronologically; simultaneous programs may share a time slot.
- Show program title, start time, network, and NEW status.
- Show an uncluttered no-listings message when there are no qualifying shows.
- Refresh the schedule daily without requiring user interaction.

## Exclusions

- Reruns, encore presentations, and repeat airings.
- Cable networks.
- Streaming services and streaming-only releases.
- Movies.
- News and sports programming.

## Display principles

- Keep the layout clean and readable from across the room.
- Time should be easy to scan; show title and network should remain clear.
- Avoid unnecessary artwork, personality text, or decorative clutter.
- Fit as many listings as can be read comfortably; do not sacrifice legibility.
- If there are more listings than fit on one screen, determine a simple rotation/pagination approach during implementation.

## Data requirements

The schedule source must provide, or allow us to reliably derive:
- Local broadcast date and start time.
- Program title.
- Network/station.
- Whether the airing is a first-run episode rather than a repeat.
- Enough metadata to exclude movies, news, and sports.

**Important:** Do not label an episode NEW based only on the fact that it has an episode number or appears in a schedule. Verify the provider's first-run/repeat semantics. If a provider cannot reliably distinguish first-run episodes, document the limitation and evaluate another source before release. Investigate API access, coverage for U.S. broadcast networks, timezone handling, rate limits, and licensing/terms before choosing a production data source.

## Tomorrow's build checklist

1. Inspect the current Niblet app SDK and public-catalog submission requirements.
2. Choose and test a reliable U.S. broadcast listings source, especially its first-run/repeat indicator.
3. Build the app and schedule-fetching logic.
4. Implement filtering for the five networks, the Central Time primetime window, first-run episodes, and included program categories.
5. Design the compact Niblet display and empty-state message.
6. Run the available formatter, validator, build, and preview checks.
7. Test dates, time zones, empty schedules, simultaneous shows, and rerun exclusion.
8. Prepare the app for the public catalog submission workflow.

## Current status

The app uses Gracenote's [lineup lookup](https://developer.tmsapi.com/docs/read/data_v1_1/lineups/Lineups_by_postal_code) for ZIP 75020 and its [new airings endpoint](https://developer.tmsapi.com/docs/data_v1_1/programs/New_shows_airing_by_day). It requires the airing's `New` qualifier and episode metadata. The OTA channel mapping is KTEN 10.1 NBC, 10.2 CW, 10.3 ABC and KXII 12.1 CBS, 12.3 FOX. Niblet refreshes every 15 minutes and cycles through chronologically sorted cards.

TVmaze's [country schedule](https://www.tvmaze.com/api#schedule) lacks local affiliate airings and a documented per-airing first-run qualifier. Gracenote's [trial terms](https://developer.tmsapi.com/page/API_Terms_of_Use) cover internal evaluation. Production requires a provider plan that permits Niblet-hosted use and public display. Confirm attribution requirements, quota, and all five channels against an authenticated response. Each installation may generate its own requests because publisher-secret apps cannot use a shared cache.

## Niblet build and submission workflow

Use the [Niblet CLI workflow](https://docs.heyniblet.com/quickstart) after verifying live listings and data rights. Store the publisher credential using the CLI's hidden prompt.

```sh
niblet apps validate .
python3 test_preview.py --output /tmp/prime-time-previews
niblet apps preview . -o /tmp/prime-time-preview.webp
niblet auth login
niblet apps push .
niblet apps secrets set api_key
# Verify the hosted rendering and submit the release with a verified listings preview.
niblet apps submit . --public
niblet apps status .
```

The first push creates the hosted app and writes its `app_id` to the manifest. Keep that ID for future revisions. Niblet adds a public submission to the catalog after approval.
