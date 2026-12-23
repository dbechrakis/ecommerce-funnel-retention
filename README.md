# E-commerce Funnel & Retention

[![Build and test](https://github.com/dbechrakis/ecommerce-funnel-retention/actions/workflows/build.yml/badge.svg)](https://github.com/dbechrakis/ecommerce-funnel-retention/actions/workflows/build.yml)

**Where does an online shop lose its buyers, and who comes back?** 4.3 million Google Analytics 4 events from Google's merchandise shop, modelled with dbt in BigQuery.

**[Open the interactive page](https://dbechrakis.github.io/ecommerce-funnel-retention/)** · [dbt docs](https://dbechrakis.github.io/ecommerce-funnel-retention/dbt/)

[![Purchase rate before and after 19 December, and the funnel for both periods](docs/page.png)](https://dbechrakis.github.io/ecommerce-funnel-retention/)

## The finding

Between 26 November and 19 December, 1.88% of visits ended in a purchase. From 20 December to 31 January it was 0.94%, half as many.

| Step | Went on from the step before, until 19 Dec | From 20 Dec | Part of the change, in points | 95% interval |
|---|---:|---:|---:|---:|
| Saw a product | 23% | 19% | -0.23 | -0.40 to -0.04 |
| Added to cart | 36% | 23% | -0.62 | -0.79 to -0.47 |
| Began checkout | 49% | 41% | -0.26 | -0.39 to -0.12 |
| Entered payment | 63% | 73% | +0.20 | +0.07 to +0.32 |
| Bought | 74% | 72% | -0.04 | -0.09 to +0.01 |

- **65% of the fall is one step:** from seeing a product to putting it in the cart.
- **It is not a different crowd.** More new visitors, who buy less, explain 15% of it. The split of devices explains nothing, and the rate fell on desktop and mobile alike.
- **Returning visitors carry the shop.** They made 26% of the visits and 63% of the visits with a purchase. But only 7.7% of new visitors were seen again in the week after their first day.

This says where the buyers were lost, not why. A shop that is busy before Christmas and quiet after it would look the same, and three months cannot tell a season from a problem.

**What I would do:** test the product page and judge the test on carts. At the rate after 20 December, a 10% better cart rate shows in about 3 weeks of traffic. A 10% better purchase rate needs about 14 weeks.

## The trap in the data

The shop did not record carts reliably before 26 November. A funnel over all three months blames the shop for a gap in its tracking. So the funnel uses only the days on which every step was recorded, and a dbt test checks that this is true for each of them.

Order ids and amounts have gaps too. They are used only from 12 November to 25 January, where 4,388 orders have a median value of $48. Repeated purchase events count once.

## How it works

```mermaid
flowchart LR
    A["GA4 export in BigQuery"] --> B["stg_events"]
    B --> C["fct_sessions"]
    B --> D["fct_orders"]
    C --> E["Marts: funnel, conversion,<br/>return, tracking"]
    B --> E
    E --> F["results/ and findings"]
    D --> F
    F --> G["Public page"]
```

- **No key is stored.** GitHub Actions signs in to Google Cloud with a short-lived token that works only for this repository.
- **The results are checked against the warehouse.** Every pull request and a monthly run build all models again and fail if a committed figure changes. The figures quoted above are tested against the same files.
- **It costs nothing.** It runs in the free BigQuery sandbox. Tables there expire after 60 days, which is why the monthly run exists.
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

Data: [Google's obfuscated GA4 sample](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset). Not affiliated with Google.

Built by [Dimitris Bechrakis](https://github.com/dbechrakis) · [MIT licence](LICENSE)
