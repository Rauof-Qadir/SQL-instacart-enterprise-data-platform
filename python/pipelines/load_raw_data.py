
import csv
import logging
import os
import sys
import time
from pathlib import Path

from psycopg import sql

# Allow imports from python/config
PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python" / "config"))

from database import get_connection


# ==========================================================
# CONFIGURATION
# ==========================================================

DATA_DIR = PROJECT_ROOT / "data" / "raw"
LOG_DIR = PROJECT_ROOT / "pipelines" / "logs"

LOG_DIR.mkdir(parents=True, exist_ok=True)

LOG_FILE = LOG_DIR / "raw_data_loading.log"

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    handlers=[
        logging.FileHandler(LOG_FILE, encoding="utf-8"),
        logging.StreamHandler(sys.stdout)
    ]
)

logger = logging.getLogger(__name__)


# ==========================================================
# DATASET CONFIGURATION
# ==========================================================

DATASETS = [
    {
        "file": "aisles.csv",
        "table": "aisles",
        "columns": ["aisle_id", "aisle"]
    },
    {
        "file": "departments.csv",
        "table": "departments",
        "columns": ["department_id", "department"]
    },
    {
        "file": "products.csv",
        "table": "products",
        "columns": [
            "product_id",
            "product_name",
            "aisle_id",
            "department_id"
        ]
    },
    {
        "file": "orders.csv",
        "table": "orders",
        "columns": [
            "order_id",
            "user_id",
            "eval_set",
            "order_number",
            "order_dow",
            "order_hour_of_day",
            "days_since_prior_order"
        ]
    },
    {
        "file": "order_products__prior.csv",
        "table": "order_products_prior",
        "columns": [
            "order_id",
            "product_id",
            "add_to_cart_order",
            "reordered"
        ]
    },
    {
        "file": "order_products__train.csv",
        "table": "order_products_train",
        "columns": [
            "order_id",
            "product_id",
            "add_to_cart_order",
            "reordered"
        ]
    }
]


# ==========================================================
# CSV HEADER VALIDATION
# ==========================================================

def validate_csv_header(file_path, expected_columns):
    with open(
        file_path,
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.reader(file)
        actual_columns = next(reader, None)

    if actual_columns != expected_columns:
        raise ValueError(
            f"Header mismatch in {file_path.name}. "
            f"Expected: {expected_columns}, "
            f"Found: {actual_columns}"
        )


# ==========================================================
# DATA LOADING
# ==========================================================

def load_dataset(connection, dataset):

    file_path = DATA_DIR / dataset["file"]
    table_name = dataset["table"]
    columns = dataset["columns"]

    if not file_path.exists():
        raise FileNotFoundError(f"Dataset not found: {file_path}")

    validate_csv_header(file_path, columns)

    logger.info("Starting load: %s", dataset["file"])

    start_time = time.perf_counter()

    # Clear the target table before a fresh full load.
    with connection.cursor() as cursor:

        cursor.execute(
            sql.SQL("TRUNCATE TABLE {}.{}").format(
                sql.Identifier("raw"),
                sql.Identifier(table_name)
            )
        )

        copy_statement = sql.SQL(
            "COPY {}.{} ({}) FROM STDIN "
            "WITH (FORMAT CSV, HEADER TRUE, NULL '')"
        ).format(
            sql.Identifier("raw"),
            sql.Identifier(table_name),
            sql.SQL(", ").join(
                sql.Identifier(column) for column in columns
            )
        )

        with cursor.copy(copy_statement) as copy:
            with open(
                file_path,
                "r",
                encoding="utf-8-sig",
                newline=""
            ) as csv_file:

                for line in csv_file:
                    copy.write(line)

        cursor.execute(
            sql.SQL("SELECT COUNT(*) FROM {}.{}").format(
                sql.Identifier("raw"),
                sql.Identifier(table_name)
            )
        )

        loaded_rows = cursor.fetchone()[0]

    elapsed = time.perf_counter() - start_time

    logger.info(
        "Completed: %s | Rows: %s | Time: %.2f seconds",
        dataset["file"],
        f"{loaded_rows:,}",
        elapsed
    )

    return {
        "file": dataset["file"],
        "table": table_name,
        "rows": loaded_rows,
        "seconds": round(elapsed, 2)
    }


# ==========================================================
# MAIN PIPELINE
# ==========================================================

def main():

    logger.info("=" * 65)
    logger.info("INSTACART RAW DATA LOADING PIPELINE")
    logger.info("=" * 65)

    results = []
    pipeline_start = time.perf_counter()

    try:
        # All six loads run in one transaction.
        # Any failure rolls back the complete batch.
        with get_connection() as connection:

            for dataset in DATASETS:
                result = load_dataset(connection, dataset)
                results.append(result)

        total_time = time.perf_counter() - pipeline_start
        total_rows = sum(item["rows"] for item in results)

        logger.info("=" * 65)
        logger.info("RAW DATA LOADING SUMMARY")
        logger.info("=" * 65)

        for item in results:
            logger.info(
                "%-30s | %12s rows | %8.2f sec",
                item["table"],
                f'{item["rows"]:,}',
                item["seconds"]
            )

        logger.info("-" * 65)
        logger.info("Total rows loaded: %s", f"{total_rows:,}")
        logger.info("Total execution time: %.2f seconds", total_time)
        logger.info("STATUS: SUCCESS")

    except Exception:
        logger.exception("RAW DATA LOADING FAILED")
        raise


if __name__ == "__main__":
    main()
