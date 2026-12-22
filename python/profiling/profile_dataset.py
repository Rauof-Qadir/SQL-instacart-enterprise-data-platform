
import csv
import json
from pathlib import Path
from datetime import datetime, timezone

# ==========================================
# ENTERPRISE DATASET PROFILING ENGINE
# ==========================================

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = PROJECT_ROOT / "data" / "raw"
REPORT_DIR = PROJECT_ROOT / "reports"

REPORT_DIR.mkdir(parents=True, exist_ok=True)

CSV_FILES = [
    "aisles.csv",
    "departments.csv",
    "orders.csv",
    "order_products__prior.csv",
    "order_products__train.csv",
    "products.csv"
]


def profile_csv(file_name):

    file_path = DATA_DIR / file_name

    if not file_path.exists():
        raise FileNotFoundError(f"Missing dataset: {file_name}")

    file_size = file_path.stat().st_size

    with open(
        file_path,
        mode="r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.DictReader(file)

        columns = reader.fieldnames

        if not columns:
            raise ValueError(f"No CSV headers found: {file_name}")

        row_count = 0
        missing_counts = {column: 0 for column in columns}
        data_types = {column: set() for column in columns}

        for row in reader:

            row_count += 1

            for column in columns:

                value = row.get(column)

                if value is None or value.strip() == "":
                    missing_counts[column] += 1

                elif value.strip().isdigit():
                    data_types[column].add("integer")

                else:
                    data_types[column].add("string")

        column_profiles = []

        for column in columns:

            missing = missing_counts[column]

            missing_percentage = (
                round((missing / row_count) * 100, 4)
                if row_count > 0 else 0
            )

            column_profiles.append({
                "column_name": column,
                "inferred_types": sorted(data_types[column]),
                "missing_values": missing,
                "missing_percentage": missing_percentage
            })

        return {
            "file_name": file_name,
            "file_size_bytes": file_size,
            "file_size_mb": round(file_size / (1024 * 1024), 2),
            "total_rows": row_count,
            "total_columns": len(columns),
            "columns": column_profiles
        }


def main():

    print("=" * 65)
    print("ENTERPRISE DATASET PROFILING ENGINE")
    print("=" * 65)

    results = []

    for file_name in CSV_FILES:

        print(f"\nProfiling: {file_name}")

        result = profile_csv(file_name)

        results.append(result)

        print(f"Rows: {result['total_rows']:,}")
        print(f"Columns: {result['total_columns']}")
        print(f"Size: {result['file_size_mb']} MB")

    report = {
        "project": "Instacart Enterprise Data Platform",
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "total_files": len(results),
        "total_records": sum(
            item["total_rows"] for item in results
        ),
        "datasets": results
    }

    json_path = REPORT_DIR / "dataset_profile.json"

    with open(json_path, "w", encoding="utf-8") as file:
        json.dump(report, file, indent=4)

    print("\n" + "=" * 65)
    print("PROFILING COMPLETED")
    print("=" * 65)

    print(f"Total files: {report['total_files']}")
    print(f"Total records: {report['total_records']:,}")
    print(f"JSON report: {json_path}")


if __name__ == "__main__":
    main()
