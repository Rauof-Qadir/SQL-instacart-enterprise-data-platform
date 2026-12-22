
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection

conn = get_connection()
cur = conn.cursor()

checks = []

def report(name, actual, expected):
    passed = actual == expected
    checks.append(passed)

    print(
        f"{name:<35} "
        f"Actual: {actual:>12,} | "
        f"Expected: {expected:>12,} | "
        f"{'PASS' if passed else 'FAIL'}"
    )

print("=" * 85)
print("FACT ORDER ITEM DATA VALIDATION")
print("=" * 85)

# 1. Source row counts
cur.execute("""
    SELECT
        (SELECT COUNT(*) FROM staging.order_products_prior),
        (SELECT COUNT(*) FROM staging.order_products_train);
""")

expected_prior, expected_train = cur.fetchone()

# 2. Warehouse partition counts
cur.execute("""
    SELECT
        COUNT(*),
        COUNT(*) FILTER (WHERE source_partition = 'prior'),
        COUNT(*) FILTER (WHERE source_partition = 'train'),
        COUNT(*) FILTER (
            WHERE reordered NOT IN (0, 1)
        )
    FROM warehouse.fact_order_item;
""")

actual_total, actual_prior, actual_train, invalid_reordered = cur.fetchone()

report(
    "TOTAL FACT RECORDS",
    actual_total,
    expected_prior + expected_train
)

report("PRIOR PARTITION", actual_prior, expected_prior)

report("TRAIN PARTITION", actual_train, expected_train)

report("INVALID REORDERED VALUES", invalid_reordered, 0)

# 3. Composite primary key constraint
cur.execute("""
    SELECT COUNT(*)
    FROM pg_constraint
    WHERE conrelid = 'warehouse.fact_order_item'::regclass
      AND contype = 'p'
      AND convalidated;
""")

valid_pk = cur.fetchone()[0]

report("VALIDATED COMPOSITE PRIMARY KEY", valid_pk, 1)

# 4. Foreign key constraints
cur.execute("""
    SELECT COUNT(*)
    FROM pg_constraint
    WHERE conrelid = 'warehouse.fact_order_item'::regclass
      AND contype = 'f'
      AND convalidated;
""")

valid_fks = cur.fetchone()[0]

report("VALIDATED FOREIGN KEYS", valid_fks, 2)

# 5. Source partition totals
print("-" * 85)
print(f"STAGING PRIOR ROWS: {expected_prior:,}")
print(f"STAGING TRAIN ROWS: {expected_train:,}")
print(f"WAREHOUSE TOTAL:    {actual_total:,}")

print("-" * 85)
print(f"CHECKS PASSED: {sum(checks)}/{len(checks)}")
print(
    "OVERALL STATUS:",
    "PASS" if all(checks) else "FAIL"
)

cur.close()
conn.close()
