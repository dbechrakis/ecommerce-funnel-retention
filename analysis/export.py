"""Read the marts from BigQuery and write the figures the page and the README use to results/.

    python -m analysis.export            # write
    python -m analysis.export --check    # fail when BigQuery gives something other than the committed files
"""

import argparse
import datetime
import json
import os
from pathlib import Path

from google.cloud import bigquery

ROOT = Path(__file__).resolve().parents[1]
PROJECT = os.environ.get("GCP_PROJECT", "ecommerce-funnel-518607")
DATASET = os.environ.get("DBT_DATASET", "funnel_dev")
TABLES = {
    "tracking": "select * from {t}.mart_tracking_daily order by day",
    "funnel": "select * from {t}.mart_funnel_daily order by day, visitor_type, device, first_channel",
    "conversion": "select * from {t}.mart_conversion order by dimension, segment",
    "return_weeks": "select * from {t}.mart_return_weeks order by cohort_week, weeks_later",
    "return_by_first_visit": "select * from {t}.mart_return_by_first_visit order by furthest_step",
    "orders": """
        select count(*) as orders, sum(purchase_events) as purchase_events, sum(revenue_usd) as revenue_usd,
          approx_quantiles(revenue_usd, 100)[offset(50)] as median_usd, avg(revenue_usd) as mean_usd
        from {t}.fct_orders
        where transaction_id is not null and order_date between
          (select min(day) from {t}.mart_tracking_daily where orders_are_reliable) and
          (select max(day) from {t}.mart_tracking_daily where orders_are_reliable)""",
}


def plain(value):
    if isinstance(value, datetime.date):
        return value.isoformat()
    if isinstance(value, float):
        return round(value, 8)
    return value


def table(rows: list[dict]) -> dict:
    """Columns once and rows as lists: a third of the size of a list of objects."""
    return {"columns": list(rows[0]), "rows": [[plain(v) for v in row.values()] for row in rows]}


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    check = parser.parse_args().check
    client = bigquery.Client(project=PROJECT)
    differing = []
    for name, sql in TABLES.items():
        rows = [dict(row) for row in client.query(sql.format(t=f"`{PROJECT}`.{DATASET}")).result()]
        text = json.dumps(table(rows), separators=(",", ":")).replace("],[", "],\n[") + "\n"
        path = ROOT / "results" / f"{name}.json"
        if check:
            if not path.exists() or path.read_text() != text:
                differing.append(name)
        else:
            path.parent.mkdir(exist_ok=True)
            path.write_text(text)
        print(f"{name}: {len(rows)} rows")
    if differing:
        raise SystemExit(f"BigQuery does not give the committed results: {', '.join(differing)}")


if __name__ == "__main__":
    main()
