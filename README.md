# E-commerce Funnel & Retention

[![Build and test](https://github.com/dbechrakis/ecommerce-funnel-retention/actions/workflows/build.yml/badge.svg)](https://github.com/dbechrakis/ecommerce-funnel-retention/actions/workflows/build.yml)

**Where does an online shop lose its buyers, and who comes back?** 4.3 million Google Analytics 4 events from Google's merchandise shop, modelled with dbt in BigQuery.

**[Open the interactive page](https://dbechrakis.github.io/ecommerce-funnel-retention/)** · **[Looker Studio dashboard](https://datastudio.google.com/reporting/58253bc6-33f9-4881-b368-0d254b00c6e7)** · [dbt docs](https://dbechrakis.github.io/ecommerce-funnel-retention/dbt/) · [Method and limits](DETAILS.md)

[![Purchase rate before and after 19 December](docs/page.png)](https://dbechrakis.github.io/ecommerce-funnel-retention/)

## The answer

Between 26 November and 19 December, 1.88% of visits ended in a purchase. From 20 December to 31 January it was 0.94%, half as many.

The table shows how many went on from the step before, and how many points of the fall each step explains.

| Step | Until 19 Dec | From 20 Dec | Points | 95% interval |
|---|---:|---:|---:|---:|
| Saw a product | 23% | 19% | -0.23 | -0.40 to -0.04 |
| Added to cart | 36% | 23% | -0.62 | -0.79 to -0.47 |
| Began checkout | 49% | 41% | -0.26 | -0.39 to -0.12 |
| Entered payment | 63% | 73% | +0.20 | +0.07 to +0.32 |
| Bought | 74% | 72% | -0.04 | -0.09 to +0.01 |

- **65% of the fall is one step:** from seeing a product to putting it in the cart.
- **It is not a different crowd.** More new visitors explain 15% of it, and devices explain nothing.
- **Returning visitors carry the shop.** They made 26% of the visits and 63% of the visits with a purchase.

**What I would do:** test the product page, and judge the test on carts. A 10% improvement then shows in about 3 weeks of traffic, against about 14 if it is judged on purchases.

## The dashboard

[![The dashboard: visits, purchases, purchase rate, and the share that went on from each step before and after 19 December](docs/dashboard.png)](https://datastudio.google.com/reporting/58253bc6-33f9-4881-b368-0d254b00c6e7)

It runs in Looker Studio, now called Data Studio, on one dbt table. Filter it by date, visitor type, device or first channel. No account is needed.

## The trap in the data

The shop did not record carts reliably before 26 November. A funnel over all three months blames the shop for a gap in its tracking. So the funnel uses only the days on which every step was recorded, and a dbt test checks each of them.

## How it works

```mermaid
flowchart LR
    A["GA4 events<br/>in BigQuery"] --> B["dbt models<br/>and tests"]
    B --> C["Funnel, return,<br/>tracking tables"]
    C --> D["Findings<br/>with intervals"]
    D --> E["Public page"]
    B --> F["Looker Studio<br/>dashboard"]
```

- **The numbers cannot go stale.** Every pull request and a monthly run rebuild everything and fail if a published figure changes.
- **No key is stored,** and it runs in the free BigQuery sandbox.

## Run it

You need a free Google Cloud project. Sign in with `gcloud auth application-default login`, then:

```bash
export GCP_PROJECT=your-project
python -m pip install -r requirements.txt
(cd dbt && dbt build --profiles-dir .)
python -m analysis.export --check   # the same figures as in results/
```

## Limits

- **It says where buyers were lost, not why.** A shop that is busy before Christmas and quiet after it would look the same.
- **I chose the date after seeing the weekly figures.** The cart is still the largest loss with the split on any day from 6 December to 6 January.
- **A visitor is a cookie,** so the true return is higher than what is measured.

The rest are in [DETAILS.md](DETAILS.md#limits).

Data: [Google's obfuscated GA4 sample](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset). Not affiliated with Google.

Built by [Dimitris Bechrakis](https://github.com/dbechrakis) · [MIT licence](LICENSE)
