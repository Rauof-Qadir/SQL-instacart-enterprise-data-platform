
import csv
import json
import sqlite3
from pathlib import Path
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "data" / "raw"
REPORTS = ROOT / "reports"

REPORTS.mkdir(exist_ok=True)

DB_PATH = REPORTS / "composite_key_audit.sqlite"


def validate_file(connection, file_name):

    print(f"\nValidating: {file_name}")

    cursor = connection.cursor()

    cursor.execute("DROP TABLE IF EXISTS audit_keys")

    cursor.execute("""
        CREATE TABLE audit_keys (
            order_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            PRIMARY KEY (order_id, product_id)
        )
    """)

    total_rows = 0
    duplicate_combinations = 0
    batch = []

    with open(DATA / file_name, encoding="utf-8-sig", newline="") as f:

        reader = csv.DictReader(f)

        for row in reader:

            total_rows += 1

            order_id = int(row["order_id"])
            product_id = int(row["product_id"])

            batch.append((order_id, product_id))

            if len(batch) >= 10000:

                before = connection.total_changes

                cursor.executemany("""
                    INSERT OR IGNORE INTO audit_keys
                    (order_id, product_id)
                    VALUES (?, ?)
                """, batch)

                inserted = connection.total_changes - before
                duplicate_combinations += len(batch) - inserted

                connection.commit()
                batch.clear()

        if batch:

            before = connection.total_changes

            cursor.executemany("""
                INSERT OR IGNORE INTO audit_keys
                (order_id, product_id)
                VALUES (?, ?)
            """, batch)

            inserted = connection.total_changes - before
            duplicate_combinations += len(batch) - inserted

            connection.commit()

    unique_combinations = cursor.execute(
        "SELECT COUNT(*) FROM audit_keys"
    ).fetchone()[0]

    result = {
        "file": file_name,
        "rows_checked": total_rows,
        "unique_combinations": unique_combinations,
        "duplicate_combinations": duplicate_combinations,
        "status": (
            "PASS" if duplicate_combinations == 0 else "FAIL"
        )
    }

    print(f"Rows checked: {total_rows:,}")
    print(f"Unique combinations: {unique_combinations:,}")
    print(f"Duplicate combinations: {duplicate_combinations:,}")
    print(f"Status: {result['status']}")

    return result


def main():

    print("=" * 70)
    print("INSTACART COMPOSITE KEY & DUPLICATE AUDIT")
    print("=" * 70)

    connection = sqlite3.connect(DB_PATH)

    try:

        connection.execute("PRAGMA journal_mode = WAL")
        connection.execute("PRAGMA synchronous = NORMAL")

        results = []

        results.append(
            validate_file(
                connection,
                "order_products__prior.csv"
            )
        )

        results.append(
            validate_file(
                connection,
                "order_products__train.csv"
            )
        )

        report = {
            "project": "Instacart Enterprise Data Platform",
            "generated_at_utc": datetime.now(
                timezone.utc
            ).isoformat(),
            "total_files": len(results),
            "total_rows_checked": sum(
                item["rows_checked"] for item in results
            ),
            "total_duplicate_combinations": sum(
                item["duplicate_combinations"] for item in results
            ),
            "overall_status": (
                "PASS"
                if all(item["status"] == "PASS" for item in results)
                else "FAIL"
            ),
            "results": results
        }

        output = REPORTS / "composite_key_report.json"

        with open(output, "w", encoding="utf-8") as f:
            json.dump(report, f, indent=4)

        print("\n" + "=" * 70)
        print(f"TOTAL ROWS: {report['total_rows_checked']:,}")
        print(
            "DUPLICATE COMBINATIONS: "
            f"{report['total_duplicate_combinations']:,}"
        )
        print(f"OVERALL STATUS: {report['overall_status']}")
        print(f"Report saved: {output}")
        print(f"SQLite database: {DB_PATH}")
        print("=" * 70)

    finally:
        connection.close()


if __name__ == "__main__":
    main()
