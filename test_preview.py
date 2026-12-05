"""Exercise the actual Niblet renderer using synthetic provider responses."""

import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent


def airing(channel, stamp, title, qualifiers=("New",), genre="Drama", prefix="EP"):
    return {
        "station": {"channel": channel},
        "startTime": stamp,
        "qualifiers": list(qualifiers),
        "program": {"tmsId": prefix + "0001", "title": title, "genres": [genre]},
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
            'def get_list(path, _key, _ttl):\n'
            '    if path.startswith("lineups?"):\n'
            '        return [{"type": "OTA", "lineupId": "fixture"}]\n'
            f'    return {response}\n\n'
        ) + source[end:]
        source = source.replace(
            "now = time.now().in_location(ZONE)",
            'now = time.parse_time("2026-03-08T07:00:00Z").in_location(ZONE)',
        )
        source = source.replace("    key = config", checks + "    key = config")
        (project / "main.star").write_text(source, encoding="utf-8")
        subprocess.run(
            [cli, "apps", "preview", str(project), "api_key=Fixture",
             "-o", str(output / f"{name}.webp")],
            check=True,
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--niblet", default="niblet")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    opening = "2026-03-08T23:00Z"
    entries = [
        airing("10.3", "2026-03-09T00:30Z", "Mystery Hour"),
        airing("12.1", opening, "Sunday Drama"),
        airing("10.1", opening, "City Stories"),
        airing("12.1", opening, "Sunday Drama"),
        airing("12.3", opening, "Repeat", ("New", "Repeat")),
        airing("12.3", opening, "Unmarked", ()),
        airing("10.2", opening, "Local News", genre="News"),
        airing("12.3", opening, "Sports", genre="Sports talk"),
        airing("12.3", opening, "Movie", prefix="MV"),
        airing("12.2", opening, "Other network"),
        airing("12.3", "2026-03-08T22:59Z", "Too early"),
        airing("12.3", "2026-03-09T03:00Z", "Too late"),
    ]
    checks = """    start, end = primetime(now)
    if start != "2026-03-08T18:00:00-05:00" or end != "2026-03-08T22:00:00-05:00":
        fail("Wrong Sunday or daylight-saving window")
    saturday = time.parse_time("2026-03-07T12:00:00Z").in_location(ZONE)
    if primetime(saturday)[0] != "2026-03-07T19:00:00-06:00":
        fail("Wrong Saturday or standard-time window")
    actual = schedule(get_list("fixture", "", 0), start, end)
    if actual != [("6:00", "CBS", "Sunday Drama"), ("6:00", "NBC", "City Stories"), ("7:30", "ABC", "Mystery Hour")]:
        fail("Unexpected listings: " + str(actual))
"""
    preview(args.niblet, args.output, "listings", entries, checks)
    preview(args.niblet, args.output, "empty", [])
    preview(args.niblet, args.output, "unavailable", None)


if __name__ == "__main__":
    main()
