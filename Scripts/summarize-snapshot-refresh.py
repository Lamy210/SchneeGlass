#!/usr/bin/env python3
"""Aggregate reviewed snapshot-refresh message bodies, never raw unified-log metadata."""
import argparse
from decimal import Decimal
import json
import re
import sys

TRIGGERS = ("manual", "filesystemEvent")
OUTCOMES = ("success", "identityMismatch", "failure", "discarded")
MAX_LINE = 256
MAX_RECORDS = 100_000
RECORD = re.compile(
    r"trigger=(manual|filesystemEvent) "
    r"outcome=(success|identityMismatch|failure|discarded) "
    r"elapsed_ms=([0-9]{1,12}(?:\.[0-9]{1,12})?)"
)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def nearest_rank(ordered, percentile):
    # Integer arithmetic: ceil(n * p / 100), using a one-based rank.
    return ordered[(len(ordered) * percentile + 99) // 100 - 1]


def summarize(stream, expected_records):
    require(type(expected_records) is int and 1 <= expected_records <= MAX_RECORDS,
            "Invalid expected record count")
    groups = {(trigger, outcome): [] for trigger in TRIGGERS for outcome in OUTCOMES}
    count = 0
    while True:
        line = stream.readline(MAX_LINE + 1)
        if not line:
            break
        require(len(line) <= MAX_LINE and line.endswith("\n"), "Incomplete record")
        match = RECORD.fullmatch(line[:-1])
        require(match is not None, "Invalid diagnostic message")
        count += 1
        require(count <= expected_records, "Record count mismatch")
        trigger, outcome, elapsed = match.groups()
        groups[(trigger, outcome)].append(Decimal(elapsed))
    require(count == expected_records, "Record count mismatch")

    def stats(values):
        ordered = sorted(values)
        if not ordered:
            return {"count": 0, "min_ms": None, "p50_ms": None, "p95_ms": None,
                    "max_ms": None}
        return {"count": len(ordered), "min_ms": float(ordered[0]),
                "p50_ms": float(nearest_rank(ordered, 50)),
                "p95_ms": float(nearest_rank(ordered, 95)),
                "max_ms": float(ordered[-1])}

    return {
        "schema_version": 1,
        "record_count": count,
        "groups": {
            trigger: {outcome: stats(groups[(trigger, outcome)]) for outcome in OUTCOMES}
            for trigger in TRIGGERS
        },
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--expected-records", type=int, required=True)
    args = parser.parse_args()
    try:
        result = summarize(sys.stdin, args.expected_records)
        print(json.dumps(result, indent=2, sort_keys=True, allow_nan=False))
    except (ValueError, OSError, UnicodeError):
        # Raw input may contain sensitive paths. Never echo it or the exception.
        print("Snapshot refresh summary failed: invalid or incomplete messages",
              file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
