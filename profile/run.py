"""Run every query in profile/ on the public GA4 sample and print the results."""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from google.cloud import bigquery

LIMIT = 20 * 10**9  # bytes one query may read


def run(path: Path) -> str:
    client = bigquery.Client()
    job = client.query(path.read_text(), job_config=bigquery.QueryJobConfig(maximum_bytes_billed=LIMIT))
    try:
        rows = [dict(row) for row in job.result()]
    except Exception as error:  # show every failing query, not only the first
        return f"## {path.stem}: FAILED {error}"
    lines = [" | ".join(str(v) for v in row.values()) for row in rows]
    head = " | ".join(rows[0]) if rows else "(no rows)"
    return "\n".join([f"## {path.stem} ({job.total_bytes_processed / 1e9:.2f} GB)", head, *lines])


if __name__ == "__main__":
    with ThreadPoolExecutor(6) as pool:
        for text in pool.map(run, sorted(Path(__file__).parent.glob("*.sql"))):
            print(text, flush=True)
