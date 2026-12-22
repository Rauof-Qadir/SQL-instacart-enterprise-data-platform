
import sys
from pathlib import Path

# ============================================================
# PROJECT PATH CONFIGURATION
# ============================================================

PROJECT_ROOT = Path(__file__).resolve().parents[2]
PYTHON_DIR = PROJECT_ROOT / "python"

sys.path.insert(0, str(PYTHON_DIR))

from config.database import get_connection


# ============================================================
# AUDIT QUERIES
# ============================================================

QUERIES = {
    "PRIMARY KEY DUPLICATES": """
        SELECT 'aisles' AS table_name,
               COUNT(*) - COUNT(DISTINCT aisle_id) AS duplicates
        FROM staging.aisles

        UNION ALL

        SELECT 'departments',
               COUNT(*) - COUNT(DISTINCT department_id)
        FROM staging.departments

        UNION ALL

        SELECT 'products',
               COUNT(*) - COUNT(DISTINCT product_id)
        FROM staging.products

        UNION ALL

        SELECT 'orders',
               COUNT(*) - COUNT(DISTINCT order_id)
        FROM staging.orders;
    """,

    "COMPOSITE KEY DUPLICATES": """
        SELECT 'order_products_prior' AS table_name,
               COUNT(*) - COUNT(DISTINCT (order_id, product_id))
                   AS duplicates
        FROM staging.order_products_prior

        UNION ALL

        SELECT 'order_products_train',
               COUNT(*) - COUNT(DISTINCT (order_id, product_id))
        FROM staging.order_products_train;
    """
}


# ============================================================
# MAIN AUDIT FUNCTION
# ============================================================

def main():

    print("=" * 65)
    print("INSTACART STAGING DATA QUALITY AUDIT")
    print("=" * 65)

    total_checks = 0
    passed_checks = 0
    failed_checks = 0

    try:
        with get_connection() as conn:

            with conn.cursor() as cur:

                for title, query in QUERIES.items():

                    print(f"\n{title}")
                    print("-" * 65)

                    cur.execute(query)

                    results = cur.fetchall()

                    for table, duplicates in results:

                        total_checks += 1

                        status = "PASS" if duplicates == 0 else "FAIL"

                        if duplicates == 0:
                            passed_checks += 1
                        else:
                            failed_checks += 1

                        print(
                            f"{table:<30} "
                            f"Duplicates: {duplicates:<10} "
                            f"{status}"
                        )

        print("\n" + "=" * 65)
        print("AUDIT SUMMARY")
        print("=" * 65)

        print(f"Total Checks : {total_checks}")
        print(f"Passed       : {passed_checks}")
        print(f"Failed       : {failed_checks}")

        if failed_checks == 0:
            print("\nOVERALL STATUS: PASS")
        else:
            print("\nOVERALL STATUS: FAIL")

    except Exception as error:

        print("\nAUDIT EXECUTION FAILED")
        print("Error:", error)


# ============================================================
# SCRIPT ENTRY POINT
# ============================================================

if __name__ == "__main__":
    main()
