import csv
import json
from pathlib import Path
from datetime import datetime, timezone
from collections import Counter

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "data" / "raw"
REPORTS = ROOT / "reports"

REPORTS.mkdir(exist_ok=True)

results = []


def audit_column(file_name, column, validator, rule_name):
    total = 0
    invalid = 0
    invalid_examples = []

    with open(DATA / file_name, encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)

        for row in reader:
            total += 1
            value = row[column]

            if not validator(value):
                invalid += 1

                if len(invalid_examples) < 5:
                    invalid_examples.append(value)

    result = {
        "file": file_name,
        "column": column,
        "rule": rule_name,
        "rows_checked": total,
        "invalid_count": invalid,
        "invalid_examples": invalid_examples,
        "status": "PASS" if invalid == 0 else "FAIL"
    }

    results.append(result)

    print(
        f"{file_name}.{column}: "
        f"{invalid:,} invalid / {total:,} checked — "
        f"{result['status']}"
    )


def is_integer(value):
    try:
        int(value)
        return True
    except (ValueError, TypeError):
        return False


def is_positive_integer(value):
    return is_integer(value) and int(value) > 0


def is_binary(value):
    return value in {"0", "1"}


def is_valid_day(value):
    return is_integer(value) and 0 <= int(value) <= 6


def is_valid_hour(value):
    return is_integer(value) and 0 <= int(value) <= 23


def is_valid_eval_set(value):
    return value in {"prior", "train", "test"}


def is_valid_days_since_prior(value):
    if value == "":
        return True

    try:
        number = float(value)
        return 0 <= number <= 30
    except ValueError:
        return False


def main():

    print("=" * 70)
    print("INSTACART BUSINESS RULE VALIDATION")
    print("=" * 70)

    print("\n1. ORDERS TABLE")

    audit_column(
        "orders.csv", "order_id",
        is_positive_integer, "order_id must be positive"
    )

    audit_column(
        "orders.csv", "user_id",
        is_positive_integer, "user_id must be positive"
    )

    audit_column(
        "orders.csv", "order_number",
        is_positive_integer, "order_number must be positive"
    )

    audit_column(
        "orders.csv", "order_dow",
        is_valid_day, "order_dow must be between 0 and 6"
    )

    audit_column(
        "orders.csv", "order_hour_of_day",
        is_valid_hour, "order_hour_of_day must be between 0 and 23"
    )

    audit_column(
        "orders.csv", "eval_set",
        is_valid_eval_set, "eval_set must be prior, train or test"
    )

    audit_column(
        "orders.csv", "days_since_prior_order",
        is_valid_days_since_prior,
        "Must be NULL or between 0 and 30"
    )

    print("\n2. ORDER PRODUCTS — PRIOR")

    for column, validator, rule in [
        ("order_id", is_positive_integer, "order_id must be positive"),
        ("product_id", is_positive_integer, "product_id must be positive"),
        ("add_to_cart_order", is_positive_integer, "Must be positive"),
        ("reordered", is_binary, "Must be 0 or 1")
    ]:
        audit_column(
            "order_products__prior.csv",
            column, validator, rule
        )

    print("\n3. ORDER PRODUCTS — TRAIN")

    for column, validator, rule in [
        ("order_id", is_positive_integer, "order_id must be positive"),
        ("product_id", is_positive_integer, "product_id must be positive"),
        ("add_to_cart_order", is_positive_integer, "Must be positive"),
        ("reordered", is_binary, "Must be 0 or 1")
    ]:
        audit_column(
            "order_products__train.csv",
            column, validator, rule
        )

    overall_status = (
        "PASS"
        if all(result["status"] == "PASS" for result in results)
        else "FAIL"
    )

    report = {
        "project": "Instacart Enterprise Data Platform",
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "total_rules": len(results),
        "passed_rules": sum(
            r["status"] == "PASS" for r in results
        ),
        "failed_rules": sum(
            r["status"] == "FAIL" for r in results
        ),
        "overall_status": overall_status,
        "validation_results": results
    }

    output = REPORTS / "business_rules_report.json"

    with open(output, "w", encoding="utf-8") as f:
        json.dump(report, f, indent=4)

    print("\n" + "=" * 70)
    print(f"TOTAL RULES: {report['total_rules']}")
    print(f"PASSED: {report['passed_rules']}")
    print(f"FAILED: {report['failed_rules']}")
    print(f"OVERALL STATUS: {overall_status}")
    print(f"Report saved: {output}")
    print("=" * 70)


if __name__ == "__main__":
    main()