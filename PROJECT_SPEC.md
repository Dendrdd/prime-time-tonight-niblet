# Prime Time Tonight — Project Specification

## Product goal

A simple, glanceable Niblet program guide for **new primetime television episodes tonight**. It should answer three questions at a glance: what is new, what time does it start, and which broadcast network is showing it?

## Initial scope

- Networks: ABC, CBS, NBC, FOX, and The CW.
- Market/time zone: Denison, Texas; display all times in Central Time.
- Primetime window: 7:00 PM through 10:00 PM Central.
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
4. Implement filtering for the five networks, 7–10 PM Central, first-run episodes, and included program categories.
5. Design the compact Niblet display and empty-state message.
6. Run the available formatter, validator, build, and preview checks.
7. Test dates, time zones, empty schedules, simultaneous shows, and rerun exclusion.
8. Prepare the app for the public catalog submission workflow.

## Current status

Repository and initial product specification created. No schedule provider has been selected and no app code has been committed yet.


## Niblet build and submission workflow

Use the Niblet CLI workflow established for this project:

```bash
# Build and validate the app using the Niblet tooling
# (confirm exact build/preview commands against the current SDK)

niblet auth login
niblet apps push .
niblet apps submit . --public
```

The public-catalog submission is reviewed/approved by Niblet; it is not a GitHub pull request. Complete the local build, validation, and preview before pushing and submitting.
