"""Turn the exported marts into the findings the page and the README quote.

    python -m analysis.findings            # write results/findings.json
    python -m analysis.findings --check    # fail when it differs from the committed file

Needs no BigQuery access: it reads only results/.
"""

import argparse
import json
import math
import random
from pathlib import Path
from statistics import NormalDist

from analysis.drivers import add, split_change, split_mix

RESULTS = Path(__file__).resolve().parents[1] / "results"
SPLIT_DAY = "2020-12-20"
DRAWS = 2000
BLOCK = 7


def load(name: str) -> list[dict]:
    data = json.loads((RESULTS / f"{name}.json").read_text())
    return [dict(zip(data["columns"], row)) for row in data["rows"]]


def interval(values: list[float]) -> list[float]:
    values = sorted(values)
    return [values[int(0.025 * len(values))], values[int(0.975 * len(values)) - 1]]


def resample(days: list[dict], rng: random.Random) -> dict:
    """Draw whole weeks of consecutive days, wrapping round the end, until the period is full.

    Neighbouring days are alike, so drawing single days would give intervals that are too narrow.
    """
    drawn = []
    while len(drawn) < len(days):
        start = rng.randrange(len(days))
        drawn += [days[(start + i) % len(days)] for i in range(BLOCK)]
    return add(drawn[: len(days)])


def compare(rows: list[dict], rng: random.Random) -> dict:
    """The two periods, the split of the change over the steps, and 95% intervals for each part."""
    names = sorted({row["day"] for row in rows})
    daily = {day: add([row for row in rows if row["day"] == day]) for day in names}
    periods = [[daily[d] for d in names if d < SPLIT_DAY], [daily[d] for d in names if d >= SPLIT_DAY]]
    counts = [add(period) for period in periods]
    result = split_change(*counts)
    draws = [split_change(*(resample(period, rng) for period in periods)) for _ in range(DRAWS)]
    change = result["after"] - result["before"]
    return {
        "counts": counts,
        "before": result["before"],
        "after": result["after"],
        "change_interval": interval([d["after"] - d["before"] for d in draws]),
        "parts": {
            step: {
                "points": part,
                "share_of_change": part / change,
                "interval": interval([d["parts"][step] for d in draws]),
            }
            for step, part in result["parts"].items()
        },
    }


def test_size(rate: float, lift: float, power: float = 0.8, alpha: float = 0.05) -> int:
    """Visitors per version for a two-sided test of two shares to find a relative lift."""
    other = rate * (1 + lift)
    z = NormalDist().inv_cdf(1 - alpha / 2) + NormalDist().inv_cdf(power)
    return math.ceil(z**2 * (rate * (1 - rate) + other * (1 - other)) / (other - rate) ** 2)


def rounded(value):
    if isinstance(value, dict):
        return {k: rounded(v) for k, v in value.items()}
    if isinstance(value, list):
        return [rounded(v) for v in value]
    return round(value, 6) if isinstance(value, float) else value


def findings() -> dict:
    rows = load("funnel")
    rng = random.Random(20201220)
    result = {"all": compare(rows, rng)}
    for kind in ("new", "returning"):
        result[kind] = compare([row for row in rows if row["visitor_type"] == kind], rng)
    result["mix"] = {}
    for dimension in ("visitor_type", "device", "first_channel"):
        groups = sorted({row[dimension] for row in rows})
        periods = [
            {g: add([r for r in rows if r[dimension] == g and (r["day"] >= SPLIT_DAY) == late]) for g in groups}
            for late in (False, True)
        ]
        change = result["all"]["after"] - result["all"]["before"]
        result["mix"][dimension] = {"share_of_change": split_mix(*periods)["mix"] / change}
        result["mix"][dimension]["rates"] = {
            g: [period[g]["purchase"] / period[g]["visits"] for period in periods] for g in groups
        }
    late = result["all"]["counts"][1]
    days = len({row["day"] for row in rows if row["day"] >= SPLIT_DAY})
    tests = {}
    for name, start, end in (("purchase", "visits", "purchase"), ("cart", "product", "cart")):
        size = test_size(late[end] / late[start], 0.1)
        tests[name] = {"rate": late[end] / late[start], "visits_per_version": size, "days": math.ceil(2 * size / (late[start] / days))}
    result["test_for_a_10_percent_lift"] = tests
    return rounded(result)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    text = json.dumps(findings(), indent=1) + "\n"
    path = RESULTS / "findings.json"
    if parser.parse_args().check:
        if path.read_text() != text:
            raise SystemExit("results/findings.json does not follow from the exported marts")
        print("findings.json follows from the exported marts")
    else:
        path.write_text(text)


if __name__ == "__main__":
    main()
