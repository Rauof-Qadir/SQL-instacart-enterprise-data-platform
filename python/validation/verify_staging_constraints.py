
import sys
from pathlib import Path

# Project configuration
PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection


def main():

    print("=" * 65)
    print("INSTACART STAGING CONSTRAINT VERIFICATION")
    print("=" * 65)

    query = """
        SELECT
            constraint_type,
            COUNT(*) AS total_constraints
        FROM information_schema.table_constraints
        WHERE constraint_schema = 'staging'
          AND constraint_type IN ('PRIMARY KEY', 'FOREIGN KEY')
        GROUP BY constraint_type
        ORDER BY constraint_type;
    """

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:

                cur.execute(query)
                results = cur.fetchall()

                counts = {
                    "PRIMARY KEY": 0,
                    "FOREIGN KEY": 0
                }

                for constraint_type, total in results:
                    counts[constraint_type] = total

                print(f"\nPRIMARY KEYS : {counts['PRIMARY KEY']}/6")
                print(f"FOREIGN KEYS : {counts['FOREIGN KEY']}/6")

                total = sum(counts.values())

                print(f"TOTAL        : {total}/12")

                print("\n" + "=" * 65)

                if total == 12:
                    print("OVERALL STATUS: PASS")
                else:
                    print("OVERALL STATUS: CHECK REQUIRED")

                print("=" * 65)

    except Exception as error:
        print("\nVERIFICATION FAILED")
        print("Error:", error)


if __name__ == "__main__":
    main()
