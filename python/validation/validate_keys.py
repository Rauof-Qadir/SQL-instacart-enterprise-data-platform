
import csv
import json
from pathlib import Path
from collections import Counter
from datetime import datetime, timezone

# ==========================================
# INSTACART PRIMARY & FOREIGN KEY AUDIT
# Disk-independent streaming validation
# ==========================================

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "data" / "raw"
REPORTS = ROOT / "reports"

REPORTS.mkdir(exist_ok=True)


def read_ids(file_name, column):
    """Load unique reference IDs from a dimension or parent table."""

    values = set()
    duplicates = 0

    with open(DATA / file_name, encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)

        for row in reader:
            value = int(row[column])

            if value in values:
                duplicates += 1

            values.add(value)

    return values, duplicates


def validate_parent(file_name, key):
    """Validate uniqueness of a primary key."""

    seen = set()
    duplicates = 0
    rows = 0

    with open(DATA / file_name, encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)

        for row in reader:
            rows += 1
            value = int(row[key])

            if value in seen:
                duplicates += 1
            else:
                seen.add(value)

    return {
        "file": file_name,
        "key": key,
        "rows": rows,
        "unique_values": len(seen),
        "duplicate_count": duplicates,
        "status": "PASS" if duplicates == 0 else "FAIL"
    }, seen


def validate_foreign_keys(file_name, fk, reference_ids):
    """Check foreign key references using streaming CSV reading."""

    rows = 0
    orphan_count = 0

    with open(DATA / file_name, encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)

        for row in reader:
            rows += 1
            value = int(row[fk])

            if value not in reference_ids:
                orphan_count += 1

    return {
        "file": file_name,
        "foreign_key": fk,
        "rows_checked": rows,
        "orphan_count": orphan_count,
        "status": "PASS" if orphan_count == 0 else "FAIL"
    }


def main():

    print("=" * 65)
    print("INSTACART PRIMARY & FOREIGN KEY AUDIT")
    print("=" * 65)

    primary_results = []
    foreign_results = []

    # Primary key validation
    dimensions = [
        ("aisles.csv", "aisle_id"),
        ("departments.csv", "department_id"),
        ("products.csv", "product_id"),
        ("orders.csv", "order_id")
    ]

    reference_data = {}

    for file_name, key in dimensions:

        print(f"\nChecking primary key: {file_name}")

        result, ids = validate_parent(file_name, key)

        primary_results.append(result)
        reference_data[key] = ids

        print(f"Rows: {result['rows']:,}")
        print(f"Unique: {result['unique_values']:,}")
        print(f"Duplicates: {result['duplicate_count']:,}")
        print(f"Status: {result['status']}")

    # Foreign key validation
    relationships = [
        ("products.csv", "aisle_id", reference_data["aisle_id"]),
        ("products.csv", "department_id", reference_data["department_id"]),
        ("order_products__prior.csv", "order_id", reference_data["order_id"]),
        ("order_products__prior.csv", "product_id", reference_data["product_id"]),
        ("order_products__train.csv", "order_id", reference_data["order_id"]),
        ("order_products__train.csv", "product_id", reference_data["product_id"])
    ]

    for file_name, fk, parent_ids in relationships:

        print(f"\nChecking foreign key: {file_name}.{fk}")

        result = validate_foreign_keys(
            file_name, fk, parent_ids
        )

        foreign_results.append(result)

        print(f"Rows checked: {result['rows_checked']:,}")
        print(f"Orphans: {result['orphan_count']:,}")
        print(f"Status: {result['status']}")

    # Final audit report
    report = {
        "project": "Instacart Enterprise Data Platform",
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "primary_key_audit": primary_results,
        "foreign_key_audit": foreign_results,
        "overall_status": (
            "PASS"
            if all(r["status"] == "PASS" for r in primary_results + foreign_results)
            else "FAIL"
        )
    }

    output = REPORTS / "key_validation_report.json"

    with open(output, "w", encoding="utf-8") as f:
        json.dump(report, f, indent=4)

    print("\n" + "=" * 65)
    print(f"OVERALL STATUS: {report['overall_status']}")
    print(f"Report saved: {output}")
    print("=" * 65)


if __name__ == "__main__":
    main()
