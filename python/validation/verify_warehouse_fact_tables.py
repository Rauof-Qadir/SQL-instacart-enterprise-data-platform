
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection

conn = get_connection()
cur = conn.cursor()

expected_tables = {
    "fact_order",
    "fact_order_item"
}

cur.execute("""
    SELECT table_name
    FROM information_schema.tables
    WHERE table_schema = 'warehouse'
      AND table_type = 'BASE TABLE'
      AND table_name IN ('fact_order', 'fact_order_item')
    ORDER BY table_name;
""")

found_tables = {row[0] for row in cur.fetchall()}

print("=" * 65)
print("WAREHOUSE FACT TABLE STRUCTURE VALIDATION")
print("=" * 65)

for table in sorted(expected_tables):
    status = "PASS" if table in found_tables else "FAIL"
    print(f"{table:<25} {status}")

# Verify fact table columns
for table in sorted(expected_tables):
    cur.execute("""
        SELECT column_name
        FROM information_schema.columns
        WHERE table_schema = 'warehouse'
          AND table_name = %s
        ORDER BY ordinal_position;
    """, (table,))

    columns = [row[0] for row in cur.fetchall()]

    print(f"\n{table}: {len(columns)} columns")
    for column in columns:
        print(f"  - {column}")

print("\n" + "-" * 65)
print("OVERALL STATUS:",
      "PASS" if expected_tables.issubset(found_tables) else "FAIL")

cur.close()
conn.close()
