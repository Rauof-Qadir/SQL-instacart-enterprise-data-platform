
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection

conn = get_connection()
cur = conn.cursor()

checks = []

def check(name, actual, expected):
    passed = actual == expected
    checks.append(passed)

    print(
        f"{name:<38} "
        f"{actual:>15,} | "
        f"{'PASS' if passed else 'FAIL'}"
    )

print("=" * 85)
print("INSTACART ENTERPRISE WAREHOUSE MASTER AUDIT")
print("=" * 85)
print(f"{'VALIDATION':<38} {'ACTUAL':>15} | STATUS")
print("-" * 85)

# DIMENSIONS
cur.execute("SELECT COUNT(*) FROM warehouse.dim_product")
check("DIM_PRODUCT", cur.fetchone()[0], 49688)

cur.execute("SELECT COUNT(*) FROM warehouse.dim_user")
check("DIM_USER", cur.fetchone()[0], 206209)

cur.execute("SELECT COUNT(*) FROM warehouse.dim_time")
check("DIM_TIME", cur.fetchone()[0], 24)

# FACT TABLES
cur.execute("SELECT COUNT(*) FROM warehouse.fact_order")
check("FACT_ORDER", cur.fetchone()[0], 3421083)

cur.execute("SELECT COUNT(*) FROM warehouse.fact_order_item")
check("FACT_ORDER_ITEM", cur.fetchone()[0], 33819106)

# SOURCE RECONCILIATION
cur.execute("""
    SELECT
        (SELECT COUNT(*) FROM staging.orders),
        (SELECT COUNT(*) FROM warehouse.fact_order);
""")
source, target = cur.fetchone()
check("ORDER SOURCE RECONCILIATION", target, source)

cur.execute("""
    SELECT
        (SELECT COUNT(*) FROM staging.order_products_prior)
        +
        (SELECT COUNT(*) FROM staging.order_products_train),
        (SELECT COUNT(*) FROM warehouse.fact_order_item);
""")
source, target = cur.fetchone()
check("ORDER ITEM SOURCE RECONCILIATION", target, source)

# FOREIGN KEY CONSTRAINT VALIDATION
cur.execute("""
    SELECT COUNT(*)
    FROM pg_constraint
    WHERE connamespace = 'warehouse'::regnamespace
      AND contype = 'f'
      AND convalidated;
""")
check("VALIDATED WAREHOUSE FOREIGN KEYS", cur.fetchone()[0], 4)

# PRIMARY KEY CONSTRAINT VALIDATION
cur.execute("""
    SELECT COUNT(*)
    FROM pg_constraint
    WHERE connamespace = 'warehouse'::regnamespace
      AND contype = 'p'
      AND convalidated;
""")
check("VALIDATED WAREHOUSE PRIMARY KEYS", cur.fetchone()[0], 5)

print("-" * 85)
print(f"TOTAL CHECKS: {len(checks)}")
print(f"PASSED:       {sum(checks)}")
print(f"FAILED:       {len(checks) - sum(checks)}")

print(
    "OVERALL STATUS:",
    "PASS" if all(checks) else "FAIL"
)

print("=" * 85)

cur.close()
conn.close()
