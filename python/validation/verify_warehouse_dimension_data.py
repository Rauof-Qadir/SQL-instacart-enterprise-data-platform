
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection

conn = get_connection()
cur = conn.cursor()

checks = [
    (
        "PRODUCT DIMENSION",
        "SELECT COUNT(*) FROM warehouse.dim_product",
        49688
    ),
    (
        "USER DIMENSION",
        "SELECT COUNT(*) FROM warehouse.dim_user",
        206209
    ),
    (
        "TIME DIMENSION",
        "SELECT COUNT(*) FROM warehouse.dim_time",
        24
    )
]

print("=" * 65)
print("WAREHOUSE DIMENSION DATA VALIDATION")
print("=" * 65)

passed = 0

for name, query, expected in checks:
    cur.execute(query)
    actual = cur.fetchone()[0]

    status = "PASS" if actual == expected else "FAIL"

    print(f"{name:<25} Expected: {expected:>8,} | Actual: {actual:>8,} | {status}")

    if status == "PASS":
        passed += 1

print("-" * 65)
print(f"VALIDATION: {passed}/{len(checks)} PASSED")

# Check time dimension completeness
cur.execute("""
    SELECT MIN(hour_24), MAX(hour_24), COUNT(DISTINCT hour_24)
    FROM warehouse.dim_time;
""")

minimum, maximum, distinct_hours = cur.fetchone()

time_pass = (
    minimum == 0
    and maximum == 23
    and distinct_hours == 24
)

print(f"TIME COVERAGE: {'PASS' if time_pass else 'FAIL'}")

print("OVERALL STATUS:",
      "PASS" if passed == 3 and time_pass else "FAIL")

cur.close()
conn.close()
