"""The figures quoted in the README and in DETAILS.md must be the ones in results/."""

import json
import unittest
from pathlib import Path

from analysis.drivers import add, split_change

ROOT = Path(__file__).resolve().parents[1]


def rows(name):
    data = json.loads((ROOT / "results" / f"{name}.json").read_text())
    return [dict(zip(data["columns"], row)) for row in data["rows"]]


class Readme(unittest.TestCase):
    def setUp(self):
        self.text = " ".join((ROOT / "README.md").read_text().split())
        self.details = " ".join((ROOT / "DETAILS.md").read_text().split())
        self.findings = json.loads((ROOT / "results" / "findings.json").read_text())

    def test_step_table(self):
        before, after = self.findings["all"]["counts"]
        names = {"product": "Saw a product", "cart": "Added to cart", "checkout": "Began checkout", "payment": "Entered payment", "purchase": "Bought"}
        previous = "visits"
        for step, name in names.items():
            part = self.findings["all"]["parts"][step]
            low, high = (100 * v for v in part["interval"])
            line = (
                f"| {name} | {before[step] / before[previous]:.0%} | {after[step] / after[previous]:.0%} "
                f"| {100 * part['points']:+.2f} | {low:+.2f} to {high:+.2f} |"
            )
            self.assertIn(line, self.text)
            previous = step

    def test_the_cart_is_the_largest_loss_on_every_split_day(self):
        self.assertIn("any day from 6 December to 6 January", self.text)
        funnel = rows("funnel")
        for day in sorted({r["day"] for r in funnel if "2020-12-06" <= r["day"] <= "2021-01-06"}):
            parts = split_change(add([r for r in funnel if r["day"] < day]), add([r for r in funnel if r["day"] >= day]))["parts"]
            self.assertEqual(min(parts, key=parts.get), "cart", day)

    def test_headline(self):
        overall = self.findings["all"]
        self.assertIn(f"{overall['before']:.2%} of visits", self.text)
        self.assertIn(f"{overall['after']:.2%}", self.text)
        self.assertIn(f"{overall['parts']['cart']['share_of_change']:.0%} of the fall", self.text)

    def test_returning_visitors(self):
        kinds = {r["segment"]: r for r in rows("conversion") if r["dimension"] == "visitor_type"}
        for field in ("visits", "purchases"):
            share = kinds["returning"][field] / (kinds["returning"][field] + kinds["new"][field])
            self.assertIn(f"{share:.0%} of the {'visits' if field == 'visits' else 'visits with a purchase'}", self.text)
        weeks = [r for r in rows("return_weeks") if r["weeks_later"] == 1]
        self.assertIn(f"{sum(r['returned'] for r in weeks) / sum(r['visitors'] for r in weeks):.1%} of new visitors", self.details)

    def test_orders(self):
        orders = rows("orders")[0]
        self.assertIn(f"{orders['orders']:,} orders", self.details)
        self.assertIn(f"${orders['median_usd']:.0f}", self.details)


if __name__ == "__main__":
    unittest.main()
