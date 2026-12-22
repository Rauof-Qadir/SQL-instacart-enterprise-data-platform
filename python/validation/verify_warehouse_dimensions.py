import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection

conn = get_connection()
cur = conn.cursor()

cur.execute("""
    SELECT table_name
    FROM information_schema.tables
    WHERE table_schema = 'warehouse'
      AND table_type = 'BASE TABLE'
    ORDER BY table_name;
""")

tables = [row[0] for row in cur.fetchall()]

expected = {
    "dim_product",
    "dim_user",
    "dim_time"
}

print("=" * 60)
print("WAREHOUSE DIMENSION TABLE VERIFICATION")
print("=" * 60)

for table in sorted(expected):
    status = "PASS" if table in tables else "FAIL"
    print(f"{table:<20} {status}")

print("-" * 60)
print(f"Expected tables: {len(expected)}")
print(f"Found tables:    {len(expected.intersection(tables))}")
print("OVERALL STATUS:  " +
      ("PASS" if expected.issubset(set(tables)) else "FAIL"))

cur.close()
conn.close()