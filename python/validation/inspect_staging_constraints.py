
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from config.database import get_connection


def main():

    query = """
        SELECT
            n.nspname AS schema_name,
            t.relname AS table_name,
            c.conname AS constraint_name,
            CASE c.contype
                WHEN 'p' THEN 'PRIMARY KEY'
                WHEN 'f' THEN 'FOREIGN KEY'
                WHEN 'u' THEN 'UNIQUE'
                WHEN 'c' THEN 'CHECK'
                ELSE c.contype::TEXT
            END AS constraint_type
        FROM pg_constraint c
        JOIN pg_class t
            ON c.conrelid = t.oid
        JOIN pg_namespace n
            ON t.relnamespace = n.oid
        WHERE n.nspname IN ('staging', 'raw')
        ORDER BY n.nspname, t.relname, c.conname;
    """

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:

                cur.execute(query)
                results = cur.fetchall()

                print("=" * 80)
                print("DATABASE CONSTRAINT INSPECTION")
                print("=" * 80)

                if not results:
                    print("No constraints found in RAW or STAGING.")
                else:
                    for row in results:
                        print(
                            f"Schema: {row[0]:<12} "
                            f"Table: {row[1]:<25} "
                            f"Name: {row[2]:<40} "
                            f"Type: {row[3]}"
                        )

                print("\nTotal constraints found:", len(results))

    except Exception as error:
        print("INSPECTION FAILED:", error)


if __name__ == "__main__":
    main()
