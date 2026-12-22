
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection

conn = get_connection()
cur = conn.cursor()

expected_indexes = {
    "idx_fact_order_user_key",
    "idx_fact_order_time_key",
    "idx_fact_order_item_product_key"
}

cur.execute("""
    SELECT indexname, tablename
    FROM pg_indexes
    WHERE schemaname = 'warehouse'
    ORDER BY indexname;
""")

indexes = cur.fetchall()
found_indexes = {row[0] for row in indexes}

print("=" * 75)
print("WAREHOUSE PERFORMANCE INDEX VALIDATION")
print("=" * 75)

passed = 0

for index in sorted(expected_indexes):
    status = "PASS" if index in found_indexes else "FAIL"
    print(f"{index:<45} {status}")

    if status == "PASS":
        passed += 1

print("-" * 75)
print(f"EXPECTED INDEXES: {len(expected_indexes)}")
print(f"PASSED:           {passed}")
print(f"TOTAL INDEXES:    {len(indexes)}")

print(
    "OVERALL STATUS:",
    "PASS" if passed == len(expected_indexes) else "FAIL"
)

cur.close()
conn.close()
