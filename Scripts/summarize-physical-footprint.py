#!/usr/bin/env python3
"""Summarize a completed physical footprint CSV without emitting raw rows."""
import argparse
from decimal import Decimal
import json
import re
import sys

HEADER = "sample,elapsed_seconds,physical_footprint_bytes\n"
MAX_SAMPLES = 10_000
MAX_LINE = 256
ROW = re.compile(r"([1-9][0-9]{0,4}),((?:0|[1-9][0-9]{0,11})(?:\.[0-9]{1,3})?),(0|[1-9][0-9]{0,19})\n")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def rank(values, percentile):
    ordered = sorted(values)
    return ordered[(len(ordered) * percentile + 99) // 100 - 1]


def summarize(stream, expected, interval, minimum_seconds):
    require(type(expected) is int and 1 <= expected <= MAX_SAMPLES, "Invalid sample count")
    require(type(interval) is int and 5 <= interval <= 3600, "Invalid interval")
    require(type(minimum_seconds) is int and 0 <= minimum_seconds <= 999_999_999_999,
            "Invalid minimum duration")
    require(stream.readline(MAX_LINE + 1) == HEADER, "Invalid header")
    times, values = [], []
    while True:
        line = stream.readline(MAX_LINE + 1)
        if not line:
            break
        require(len(times) < expected, "Sample count mismatch")
        match = ROW.fullmatch(line)
        require(match is not None, "Invalid record")
        index, elapsed, size = match.groups()
        require(int(index) == len(times) + 1, "Invalid sample sequence")
        elapsed, size = Decimal(elapsed), int(size)
        require(not times or elapsed >= times[-1], "Elapsed time decreased")
        require(size <= 2**64 - 1, "Invalid footprint")
        times.append(elapsed)
        values.append(size)
    require(len(times) == expected, "Sample count mismatch")
    span = times[-1] - times[0]
    require(span >= minimum_seconds, "Observed duration below minimum")
    gaps = [b - a for a, b in zip(times, times[1:])]
    width = max(1, expected // 5) if expected >= 2 else 0
    first = rank(values[:width], 50) if width else None
    last = rank(values[-width:], 50) if width else None
    return {
        "schema_version": 1,
        "sample_count": expected,
        "nominal_wait_seconds": interval,
        "observed_span_seconds": float(span),
        "max_observation_gap_seconds": float(max(gaps)) if gaps else None,
        "gaps_over_twice_nominal_wait": sum(gap > 2 * interval for gap in gaps),
        "window_sample_count": width,
        "physical_footprint_bytes": {
            "min": min(values), "p50_nearest_rank": rank(values, 50),
            "p95_nearest_rank": rank(values, 95), "max": max(values),
            "first_window_p50": first, "last_window_p50": last,
            "last_minus_first_p50": last - first if width else None,
        },
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--expected-samples", required=True, type=int)
    parser.add_argument("--interval", required=True, type=int)
    parser.add_argument("--minimum-observed-seconds", required=True, type=int)
    args = parser.parse_args()
    try:
        result = summarize(sys.stdin, args.expected_samples, args.interval,
                           args.minimum_observed_seconds)
        print(json.dumps(result, sort_keys=True, indent=2, allow_nan=False))
    except (ValueError, OSError, UnicodeError):
        print("Physical footprint summary failed: invalid or incomplete CSV", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
