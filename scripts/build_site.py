"""Build the public page in _site/ from site/ and the committed results.

    python scripts/build_site.py

The dbt docs are added under _site/dbt/ when dbt/target/static_index.html exists (`dbt docs generate --static`).
"""

import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NAMES = ["findings", "funnel", "tracking", "conversion", "return_weeks", "return_by_first_visit"]


def build(target: Path) -> None:
    if target.exists():
        shutil.rmtree(target)
    shutil.copytree(ROOT / "site", target)
    data = {name: json.loads((ROOT / "results" / f"{name}.json").read_text()) for name in NAMES}
    (target / "data.js").write_text(f"const DATA = {json.dumps(data, separators=(',', ':'))};\n")
    docs = ROOT / "dbt" / "target" / "static_index.html"
    if docs.exists():
        (target / "dbt").mkdir()
        shutil.copy(docs, target / "dbt" / "index.html")
    print(f"Built {target}, dbt docs {'included' if docs.exists() else 'missing'}")


if __name__ == "__main__":
    build(ROOT / "_site")
