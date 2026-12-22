
import sys
from pathlib import Path

# ============================================================
# PROJECT CONFIGURATION
# ============================================================

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection


# ============================================================
# FOREIGN KEY AUDIT QUERIES
# ============================================================

QUERIES = {
    "PRODUCTS -> AISLES": """
        SELECT COUNT(*)
        FROM staging.products p
        LEFT JOIN staging.aisles a
            ON p.aisle_id = a.aisle_id
        WHERE a.aisle_id IS NULL;
    """,

    "PRODUCTS -> DEPARTMENTS": """
        SELECT COUNT(*)
        FROM staging.products p
        LEFT JOIN staging.departments d
            ON p.department_id = d.department_id
        WHERE d.department_id IS NULL;
    """,

    "PRIOR -> ORDERS": """
        SELECT COUNT(*)
        FROM staging.order_products_prior op
        LEFT JOIN staging.orders o
            ON op.order_id = o.order_id
        WHERE o.order_id IS NULL;
    """,

    "PRIOR -> PRODUCTS": """
        SELECT COUNT(*)
        FROM staging.order_products_prior op
        LEFT JOIN staging.products p
            ON op.product_id = p.product_id
        WHERE p.product_id IS NULL;
    """,

    "TRAIN -> ORDERS": """
        SELECT COUNT(*)
        FROM staging.order_products_train op
        LEFT JOIN staging.orders o
            ON op.order_id = o.order_id
        WHERE o.order_id IS NULL;
    """,

    "TRAIN -> PRODUCTS": """
        SELECT COUNT(*)
        FROM staging.order_products_train op
        LEFT JOIN staging.products p
            ON op.product_id = p.product_id
        WHERE p.product_id IS NULL;
    """
}


# ============================================================
# MAIN AUDIT
# ============================================================

def main():

    print("=" * 65)
    print("INSTACART STAGING FOREIGN KEY INTEGRITY AUDIT")
    print("=" * 65)

    passed = 0
    failed = 0

    try:

        with get_connection() as conn:

            with conn.cursor() as cur:

                for relationship, query in QUERIES.items():

                    cur.execute(query)
                    orphan_count = cur.fetchone()[0]

                    status = "PASS" if orphan_count == 0 else "FAIL"

                    if orphan_count == 0:
                        passed += 1
                    else:
                        failed += 1

                    print(
                        f"{relationship:<35} "
                        f"Orphans: {orphan_count:<10} "
                        f"{status}"
                    )

        print("\n" + "=" * 65)
        print("FOREIGN KEY AUDIT SUMMARY")
        print("=" * 65)

        print(f"Total Checks : {len(QUERIES)}")
        print(f"Passed       : {passed}")
        print(f"Failed       : {failed}")

        print(
            "\nOVERALL STATUS:",
            "PASS" if failed == 0 else "FAIL"
        )

    except Exception as error:

        print("\nAUDIT FAILED")
        print("Error:", error)


if __name__ == "__main__":
    main()
