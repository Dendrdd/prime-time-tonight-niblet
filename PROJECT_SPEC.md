# Prime Time Tonight — Project Specification

## Product goal

A simple, glanceable Niblet program guide for **new primetime television episodes tonight**. It should answer three questions at a glance: what is new, what time does it start, and which broadcast network is showing it?

## Initial scope

- Networks: ABC, CBS, NBC, FOX, and The CW.
- Market/time zone: national U.S. network schedule, with all times displayed in Eastern Time.
- Primetime starts at 8:00 PM Monday through Saturday and 7:00 PM Sunday, with an 11:00 PM cutoff for show starts. This follows the [Eastern Time industry window cited by the FCC](https://docs.fcc.gov/public/attachments/FCC-11-36A1_Rcd.pdf#page=129).
- Day: today's schedule by the Eastern Time calendar.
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
- Show multiple listings in a vertical ticker; repeat the beginning at the bottom so the list wraps. Long titles wrap onto extra lines.

## Data requirements

The schedule source must provide, or allow us to reliably derive:
- Broadcast date and start time, with a timezone-aware timestamp.
- Program title.
- Network/station.
- Whether the airing is a first-run episode rather than a repeat.
- Enough metadata to exclude movies, news, and sports.

**Important:** Do not label an episode NEW based only on the fact that it has an episode number or appears in a schedule. Verify the provider's first-run/repeat semantics. If a provider cannot reliably distinguish first-run episodes, document the limitation and evaluate another source before release. Investigate API access, coverage for U.S. broadcast networks, timezone handling, rate limits, and licensing/terms before choosing a production data source.

## Tomorrow's build checklist

1. Inspect the current Niblet app SDK and public-catalog submission requirements.
2. Choose and test a reliable U.S. broadcast listings source, especially its first-run/repeat indicator.
3. Build the app and schedule-fetching logic.
4. Implement filtering for the five networks, the Eastern Time primetime window, first-run episodes, and included program categories.
5. Design the compact Niblet display and empty-state message.
6. Run the available formatter, validator, build, and preview checks.
7. Test dates, time zones, empty schedules, simultaneous shows, and rerun exclusion.
8. Prepare the app for the public catalog submission workflow.

## Current status

The app uses [TVmaze's U.S. schedule](https://www.tvmaze.com/api#schedule). TVmaze [tracks premiere airings and excludes reruns by policy](https://www.tvmaze.com/threads/1541/schedule-api-documentationnew-filter). The app filters for regular episodes on the five U.S. networks, converts TVmaze's timestamps to Eastern Time and scrolls chronologically through the entire guide and wraps to its first listings. Niblet refreshes the app every 15 minutes.

The feed is free, requires no credential, and uses [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) for its data. The app credits TVmaze on the display and in its catalog description. National airings can differ from individual affiliate schedules.

## Niblet build and submission workflow

Use the [Niblet CLI workflow](https://docs.heyniblet.com/quickstart) after verifying live listings and inspecting the preview.

```sh
niblet apps validate .
python3 test_preview.py --output /tmp/prime-time-previews
niblet apps preview . -o /tmp/prime-time-preview.webp
niblet auth login
niblet apps push .
niblet apps submit . --public
niblet apps status .
```

The first push creates the hosted app and writes its `app_id` to the manifest. Keep that ID for future revisions. Niblet adds a public submission to the catalog after approval.

