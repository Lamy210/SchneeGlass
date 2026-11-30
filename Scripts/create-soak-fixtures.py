#!/usr/bin/env python3
"""Create only disposable, synthetic S01 folders in a new private temporary root."""
import argparse
import json
from pathlib import Path
import sys
import tempfile

COUNTS = (1, 4, 8, 16)
PROFILES = {"empty": (0,), "500": (500,), "501": (501,), "mixed": (0, 500, 501)}


def create_fixture(glasses, profile):
    if type(glasses) is not int or glasses not in COUNTS or profile not in PROFILES:
        raise ValueError("Invalid fixture plan")
    if profile == "mixed" and glasses == 1:
        raise ValueError("Mixed fixture requires multiple Glasses")
    counts = PROFILES[profile]
    root = Path(tempfile.mkdtemp(prefix="schneeglass-soak-"))
    folders = []
    for index in range(glasses):
        folder = root / f"glass-{index + 1:02d}"
        folder.mkdir(mode=0o700)
        count = counts[index % len(counts)]
        for number in range(1, count + 1):
            path = folder / f"fixture-{number:03d}.txt"
            with path.open("xb") as output:
                output.write(f"SchneeGlass synthetic fixture {number:03d}\n".encode("ascii"))
        folders.append({"name": folder.name, "regular_files": count})
    return {"schema_version": 1, "profile": profile, "glass_count": glasses,
            "root": str(root), "folders": folders}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--glasses", type=int, choices=COUNTS, required=True)
    parser.add_argument("--profile", choices=PROFILES, required=True)
    args = parser.parse_args()
    try:
        result = create_fixture(args.glasses, args.profile)
        print(json.dumps(result, sort_keys=True, indent=2))
    except (OSError, ValueError):
        # Do not emit a success manifest for a partially created fixture or echo paths.
        print("Fixture creation failed; a partial temporary root may remain", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
