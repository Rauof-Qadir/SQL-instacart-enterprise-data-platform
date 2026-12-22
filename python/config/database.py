import os
from pathlib import Path
import psycopg
from dotenv import load_dotenv

# Resolve project root (<repo>/python/config/database.py -> <repo>)
PROJECT_ROOT = Path(__file__).resolve().parents[2]
ENV_PATH = PROJECT_ROOT / ".env"

# Load environment variables without overriding explicit OS/CI env vars
load_dotenv(dotenv_path=ENV_PATH, override=False)

REQUIRED_DB_VARS = ("DB_HOST", "DB_PORT", "DB_NAME", "DB_USER", "DB_PASSWORD")


def get_connection() -> psycopg.Connection:
    """Create and return a PostgreSQL connection using .env settings."""
    missing = [key for key in REQUIRED_DB_VARS if not os.getenv(key)]
    if missing:
        raise ValueError(
            f"Missing required database environment variables in {ENV_PATH}: {', '.join(missing)}"
        )

    raw_port = os.getenv("DB_PORT", "").strip()
    try:
        port = int(raw_port)
    except ValueError as exc:
        raise ValueError(f"DB_PORT must be a valid integer, got: {raw_port!r}") from exc

    return psycopg.connect(
        host=os.getenv("DB_HOST").strip(),
        port=port,
        dbname=os.getenv("DB_NAME").strip(),
        user=os.getenv("DB_USER").strip(),
        password=os.getenv("DB_PASSWORD"),
    )