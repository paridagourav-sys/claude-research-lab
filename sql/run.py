"""Run every query in this folder. Needs only Python: python3 sql/run.py"""
import csv, sqlite3
from pathlib import Path

root = Path(__file__).resolve().parent.parent
db = sqlite3.connect(":memory:")

for path in sorted((root / "data").glob("*.csv")):
    with open(path, newline="") as f:
        rows = list(csv.reader(f))
    cols = ", ".join(f'"{c}" NUMERIC' for c in rows[0])
    db.execute(f'CREATE TABLE "{path.stem}" ({cols})')
    marks = ", ".join("?" * len(rows[0]))
    db.executemany(f'INSERT INTO "{path.stem}" VALUES ({marks})',
                   [[v if v != "" else None for v in r] for r in rows[1:]])

for path in sorted((root / "sql").glob("*.sql")):
    print(f"\n== {path.name}")
    for statement in path.read_text().split(";\n"):
        if not statement.strip():
            continue
        cur = db.execute(statement)
        print(" | ".join(d[0] for d in cur.description))
        for row in cur:
            print(" | ".join("" if v is None else str(v) for v in row))
