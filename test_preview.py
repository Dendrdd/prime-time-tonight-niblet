"""Exercise the actual Niblet renderer using synthetic provider responses."""

import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent


def airing(network, stamp, title, kind="Scripted", episode_type="regular", country="US"):
    return {
        "airstamp": stamp,
        "type": episode_type,
        "show": {
            "name": title, "type": kind, "genres": [],
            "network": {"name": network, "country": {"code": country}},
        },
    }


def preview(cli, output, name, airings, checks=""):
    with tempfile.TemporaryDirectory() as folder:
        project = Path(folder)
        shutil.copy(HERE / "manifest.yaml", project)
        source = (HERE / "main.star").read_text(encoding="utf-8")
        start = source.index("def get_list(")
        end = source.index("def primetime(")
        response = "None" if airings is None else json.dumps(airings)
        source = source[:start] + (
            'def get_list(_date):\n'
            f'    return {response}\n\n'
        ) + source[end:]
        source = source.replace(
            "now = time.now().in_location(ZONE)",
            'now = time.parse_time("2026-03-08T07:00:00Z").in_location(ZONE)',
        )
        source = source.replace("    start, end = primetime(now)\n", checks + "    start, end = primetime(now)\n")
        (project / "main.star").write_text(source, encoding="utf-8")
        subprocess.run(
            [cli, "apps", "preview", str(project),
             "-o", str(output / f"{name}.webp")],
            check=True,
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--niblet", default="niblet")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    opening = "2026-03-08T23:00:00+00:00"
    entries = [
        airing("ABC", "2026-03-09T00:30:00+00:00", "Mystery Hour"),
        airing("CBS", opening, "Sunday Drama"),
        airing("NBC", opening, "City Stories"),
        airing("CBS", opening, "Sunday Drama"),
        airing("The CW", opening, "Local News", kind="News"),
        airing("FOX", opening, "Sports", kind="Sports"),
        airing("FOX", opening, "Special", episode_type="significant_special"),
        airing("Other", opening, "Other network"),
        airing("ABC", opening, "Foreign network", country="AU"),
        airing("FOX", "2026-03-08T22:59:00+00:00", "Too early"),
        airing("FOX", "2026-03-09T03:00:00+00:00", "Too late"),
    ]
    checks = """    start, end = primetime(now)
    if start != "2026-03-08T19:00:00-04:00" or end != "2026-03-08T23:00:00-04:00":
        fail("Wrong Sunday or daylight-saving window")
    saturday = time.parse_time("2026-03-07T12:00:00Z").in_location(ZONE)
    if primetime(saturday)[0] != "2026-03-07T20:00:00-05:00":
        fail("Wrong Saturday or standard-time window")
    actual = schedule(get_list("fixture"), start, end)
    if actual != [("7:00", "CBS", "Sunday Drama"), ("7:00", "NBC", "City Stories"), ("8:30", "ABC", "Mystery Hour")]:
        fail("Unexpected listings: " + str(actual))
    if ticker_entries(actual) != actual + actual[:2]:
        fail("Ticker did not wrap to the beginning")
    if title_lines("A Very Long Mystery Series") != ["A Very Long", "Mystery Series"]:
        fail("Long title did not wrap")
    if ticker_entries(actual[:1]) != actual[:1]:
        fail("Single listing was unexpectedly duplicated")
"""
    preview(args.niblet, args.output, "listings", entries, checks)
    busy = [airing("ABC", "2026-03-09T00:00:00+00:00", "Long Program Title Number " + str(i)) for i in range(12)]
    busy_checks = """    start, end = primetime(now)
    actual = schedule(get_list("fixture"), start, end)
    if len(actual) != 12 or ticker_entries(actual) != actual + actual[:2]:
        fail("Busy schedule lost listings or did not wrap")
"""
    preview(args.niblet, args.output, "busy", busy, busy_checks)
    preview(args.niblet, args.output, "single", entries[:1])
    preview(args.niblet, args.output, "empty", [])
    preview(args.niblet, args.output, "unavailable", None)


if __name__ == "__main__":
    main()

