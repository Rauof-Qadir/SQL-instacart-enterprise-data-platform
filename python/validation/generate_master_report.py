
import json
from pathlib import Path
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
REPORTS = ROOT / "reports"


def load_report(file_name):
    path = REPORTS / file_name

    if not path.exists():
        raise FileNotFoundError(
            f"Required report not found: {path}"
        )

    with open(path, encoding="utf-8") as f:
        return json.load(f)


def main():

    print("=" * 70)
    print("INSTACART DATA QUALITY MASTER REPORT")
    print("=" * 70)

    # Load existing audit reports
    profile = load_report("dataset_profile.json")
    keys = load_report("key_validation_report.json")
    business = load_report("business_rules_report.json")
    composite = load_report("composite_key_report.json")

    # Dataset profiling summary
    dataset_files = profile["datasets"]

    total_rows = profile["total_records"]

    # Primary and foreign key summary
    key_results = (
        keys["primary_key_audit"]
        + keys["foreign_key_audit"]
    )

    key_passed = sum(
        item["status"] == "PASS" for item in key_results
    )

    # Business rule summary
    business_passed = business["passed_rules"]
    business_failed = business["failed_rules"]

    # Composite key summary
    composite_duplicates = (
        composite["total_duplicate_combinations"]
    )

    # Overall audit status
    audit_statuses = [
        keys["overall_status"],
        business["overall_status"],
        composite["overall_status"]
    ]

    overall_status = (
        "PASS"
        if all(status == "PASS" for status in audit_statuses)
        else "FAIL"
    )

    master_report = {

        "project": "Instacart Enterprise Grocery Intelligence Platform",

        "generated_at_utc": datetime.now(
            timezone.utc
        ).isoformat(),

        "overall_status": overall_status,

        "dataset_summary": {
            "files_profiled": len(dataset_files),
            "total_rows_across_files": total_rows,
            "files": [
    {
        "file_name": item["file_name"],
        "total_rows": item["total_rows"],
        "total_columns": item["total_columns"],
        "file_size_mb": item["file_size_mb"]
    }
    for item in dataset_files
]
        },

        "primary_foreign_key_audit": {
            "total_checks": len(key_results),
            "passed": key_passed,
            "failed": len(key_results) - key_passed,
            "status": keys["overall_status"]
        },

        "business_rules_audit": {
            "total_rules": business["total_rules"],
            "passed": business_passed,
            "failed": business_failed,
            "status": business["overall_status"]
        },

        "composite_key_audit": {
            "files_checked": composite["total_files"],
            "rows_checked": composite["total_rows_checked"],
            "duplicate_combinations": composite_duplicates,
            "status": composite["overall_status"]
        },

        "quality_summary": {
            "primary_foreign_key_checks_passed": key_passed,
            "business_rules_passed": business_passed,
            "composite_key_duplicates": composite_duplicates,
            "overall_status": overall_status
        }
    }

    output = REPORTS / "data_quality_master_report.json"

    with open(output, "w", encoding="utf-8") as f:
        json.dump(master_report, f, indent=4)

    print(f"\nDataset files: {len(dataset_files)}")
    print(f"Total dataset rows: {total_rows:,}")
    print(f"Key checks passed: {key_passed}/{len(key_results)}")
    print(
        f"Business rules passed: "
        f"{business_passed}/{business['total_rules']}"
    )
    print(
        f"Composite duplicates: {composite_duplicates:,}"
    )

    print("\n" + "=" * 70)
    print(f"OVERALL STATUS: {overall_status}")
    print(f"Master report saved: {output}")
    print("=" * 70)


if __name__ == "__main__":
    main()
