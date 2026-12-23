"""Which step explains a change in the purchase rate."""

from itertools import pairwise
import math

STEPS = ["visits", "product", "cart", "checkout", "payment", "purchase"]


def step_rates(counts: dict) -> list[float]:
    """Share of the visits at each step that go on to the next one."""
    return [counts[b] / counts[a] for a, b in pairwise(STEPS)]


def split_change(before: dict, after: dict) -> dict:
    """Split the change in purchases per visit over the steps, exactly.

    The purchase rate is the product of the step rates, so its logarithm is their sum. Each step gets its part of
    the change in the logarithm, times the change in the rate (the logarithmic mean method). No step comes first,
    and the parts add up to the whole change.
    """
    old, new = (counts["purchase"] / counts["visits"] for counts in (before, after))
    if old == new:
        raise ValueError("The rate did not change")
    weight = (new - old) / math.log(new / old)
    parts = [weight * math.log(b / a) for a, b in zip(step_rates(before), step_rates(after))]
    return {"before": old, "after": new, "parts": dict(zip(STEPS[1:], parts))}


def add(rows: list[dict]) -> dict:
    return {step: sum(row[step] for row in rows) for step in STEPS}


def split_mix(before: dict[str, dict], after: dict[str, dict]) -> dict:
    """Split the change in the rate into who came (the mix of groups) and what each group did.

    Uses the average of the two periods as the base, so neither period is preferred.
    """
    share = [{g: c["visits"] / sum(x["visits"] for x in period.values()) for g, c in period.items()} for period in (before, after)]
    rate = [{g: c["purchase"] / c["visits"] for g, c in period.items()} for period in (before, after)]
    mix = sum((share[1][g] - share[0][g]) * (rate[0][g] + rate[1][g]) / 2 for g in before)
    within = {g: (rate[1][g] - rate[0][g]) * (share[0][g] + share[1][g]) / 2 for g in before}
    return {"mix": mix, "within": within}
