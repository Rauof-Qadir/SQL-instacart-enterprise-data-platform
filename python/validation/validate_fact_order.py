
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection

conn = get_connection()
cur = conn.cursor()

checks = []

def add_check(name, actual, expected):
    status = actual == expected
    checks.append(status)
    print(
        f"{name:<35} "
        f"Actual: {actual:>12,} | "
        f"Expected: {expected:>12,} | "
        f"{'PASS' if status else 'FAIL'}"
    )

print("=" * 75)
print("FACT ORDER DATA VALIDATION")
print("=" * 75)

# 1. Row count comparison
cur.execute("SELECT COUNT(*) FROM staging.orders")
staging_count = cur.fetchone()[0]

cur.execute("SELECT COUNT(*) FROM warehouse.fact_order")
fact_count = cur.fetchone()[0]

add_check("TOTAL ORDER RECORDS", fact_count, staging_count)

# 2. Duplicate order IDs
cur.execute("""
    SELECT COUNT(*)
    FROM (
        SELECT order_id
        FROM warehouse.fact_order
        GROUP BY order_id
        HAVING COUNT(*) > 1
    ) duplicates;
""")
duplicates = cur.fetchone()[0]

add_check("DUPLICATE ORDER IDS", duplicates, 0)

# 3. Missing user dimension mappings
cur.execute("""
    SELECT COUNT(*)
    FROM warehouse.fact_order f
    LEFT JOIN warehouse.dim_user u
        ON f.user_key = u.user_key
    WHERE u.user_key IS NULL;
""")
missing_users = cur.fetchone()[0]

add_check("MISSING USER MAPPINGS", missing_users, 0)

# 4. Missing time dimension mappings
cur.execute("""
    SELECT COUNT(*)
    FROM warehouse.fact_order f
    LEFT JOIN warehouse.dim_time t
        ON f.time_key = t.time_key
    WHERE t.time_key IS NULL;
""")
missing_times = cur.fetchone()[0]

add_check("MISSING TIME MAPPINGS", missing_times, 0)

# 5. NULL preservation
cur.execute("""
    SELECT COUNT(*)
    FROM staging.orders
    WHERE days_since_prior_order IS NULL;
""")
expected_nulls = cur.fetchone()[0]

cur.execute("""
    SELECT COUNT(*)
    FROM warehouse.fact_order
    WHERE days_since_prior_order IS NULL;
""")
actual_nulls = cur.fetchone()[0]

add_check("NULL VALUE PRESERVATION", actual_nulls, expected_nulls)

print("-" * 75)
print(f"CHECKS PASSED: {sum(checks)}/{len(checks)}")
print("OVERALL STATUS:", "PASS" if all(checks) else "FAIL")

cur.close()
conn.close()
