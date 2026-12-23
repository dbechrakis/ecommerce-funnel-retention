import random
import unittest

from analysis.drivers import STEPS, add, split_change, split_mix
from analysis.findings import BLOCK, resample
from analysis.findings import test_size as size_per_version


def counts(*values):
    return dict(zip(STEPS, values))


class SplitChange(unittest.TestCase):
    before = counts(1000, 500, 200, 100, 80, 40)

    def test_parts_add_up_to_the_change(self):
        result = split_change(self.before, counts(3000, 1000, 330, 200, 100, 70))
        self.assertAlmostEqual(sum(result["parts"].values()), result["after"] - result["before"], places=12)

    def test_a_change_in_one_step_goes_to_that_step(self):
        # The cart rate halves and every other rate stays
        parts = split_change(self.before, counts(1000, 500, 100, 50, 40, 20))["parts"]
        self.assertAlmostEqual(parts["cart"], -0.02)
        for step in ("product", "checkout", "payment", "purchase"):
            self.assertAlmostEqual(parts[step], 0)

    def test_swapping_the_periods_flips_the_signs(self):
        after = counts(900, 500, 150, 70, 60, 20)
        there, back = split_change(self.before, after)["parts"], split_change(after, self.before)["parts"]
        for step, part in there.items():
            self.assertAlmostEqual(part, -back[step])


class SplitMix(unittest.TestCase):
    def test_same_rates_in_each_group_is_all_mix(self):
        before = {"new": counts(900, 0, 0, 0, 0, 9), "back": counts(100, 0, 0, 0, 0, 5)}
        after = {"new": counts(500, 0, 0, 0, 0, 5), "back": counts(500, 0, 0, 0, 0, 25)}
        result = split_mix(before, after)
        self.assertAlmostEqual(result["mix"], 0.030 - 0.014)
        self.assertAlmostEqual(sum(result["within"].values()), 0)


class Resampling(unittest.TestCase):
    def test_draws_as_many_days_as_the_period_has(self):
        days = [counts(1, 1, 1, 1, 1, 1)] * (BLOCK * 3 + 2)
        self.assertEqual(resample(days, random.Random(1))["visits"], len(days))

    def test_add(self):
        self.assertEqual(add([counts(1, 2, 3, 4, 5, 6)] * 2), counts(2, 4, 6, 8, 10, 12))


class TestSize(unittest.TestCase):
    def test_matches_a_textbook_value(self):
        # 10% against 11%, 5% two-sided, 80% power: 14,749 to 14,752 depending on rounding
        self.assertAlmostEqual(size_per_version(0.10, 0.10), 14_750, delta=5)


if __name__ == "__main__":
    unittest.main()
