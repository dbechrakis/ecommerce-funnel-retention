# E-commerce Funnel & Retention: the data, the method and the limits

The short version is in the [README](README.md).

## Findings in full

- **65% of the fall is one step:** from seeing a product to putting it in the cart.
- **It is not a different crowd.** More new visitors, who buy less, explain 15% of it. The split of devices explains nothing, and the rate fell on desktop and mobile alike.
- **Returning visitors carry the shop.** They made 26% of the visits and 63% of the visits with a purchase. But only 7.7% of new visitors were seen again in the week after their first day.

This says where the buyers were lost, not why. A shop that is busy before Christmas and quiet after it would look the same, and three months cannot tell a season from a problem.

**What I would do:** test the product page and judge the test on carts. At the rate after 20 December, a 10% better cart rate shows in about 3 weeks of traffic. A 10% better purchase rate needs about 14 weeks.

## The trap in the data

The shop did not record carts reliably before 26 November. A funnel over all three months blames the shop for a gap in its tracking. So the funnel uses only the days on which every step was recorded, and a dbt test checks that this is true for each of them.

Order ids and amounts have gaps too. They are used only from 12 November to 25 January, where 4,388 orders have a median value of $48. Repeated purchase events count once.

## How it works

- **No key is stored.** GitHub Actions signs in to Google Cloud with a short-lived token that works only for this repository.
- **The results are checked against the warehouse.** Every pull request and a monthly run build all models again and fail if a committed figure changes. The figures quoted above are tested against the same files.
- **It costs nothing.** It runs in the free BigQuery sandbox. Tables there expire after 60 days, which is why the monthly run exists.
- **The dashboard reads one table,** `dash_funnel`, with a row per step for each day and segment. A dbt test checks that its totals are those of the funnel.
- **Intervals respect the data.** Purchase rates treat the visitor as the unit, not the visit. The change between periods is resampled in whole weeks, because neighbouring days are alike.

## Run it

You need a Google Cloud project. The free sandbox is enough. Sign in with `gcloud auth application-default login`, then:

```bash
export GCP_PROJECT=your-project
python -m pip install -r requirements.txt
(cd dbt && dbt build --profiles-dir .)
python -m analysis.export --check   # the same figures as in results/
python scripts/build_site.py        # the page, in _site/
```

The findings and the tests need no Google account: `python -m analysis.findings --check` and `python -m unittest discover -s tests -t .`

## Limits

- I chose 20 December after seeing the weekly figures, so the fall itself is a description and not a test. The conclusion does not hang on the date: with the split on any day from 6 December to 6 January, the cart is still the step with the largest loss.
- Google obfuscated the export. Some sources are hidden, a few order ids are shared by different visitors, and totals do not always agree.
- A visitor is a cookie. Someone who changes device or clears cookies counts as new, so the true return is higher.
- Channels are the ones that first brought the visitor. The export does not give one for each visit.
- First visits that stopped at the checkout return less often than those that stopped at the cart (13% against 36%). I found no explanation in the data. A cookie that changes around the checkout would do it.
