import argparse
from pathlib import Path

from src.utils.sql_executor import execute_sql_file


def run_profiling() -> None:
    """Execute a selected data profiling SQL file."""

    parser = argparse.ArgumentParser(
        description="Run BigQuery data profiling."
    )

    parser.add_argument(
        "file",
        help="SQL profiling file name"
    )

    args = parser.parse_args()

    sql_path = Path("sql/profiling") / args.file

    if not sql_path.is_file():
        raise FileNotFoundError(sql_path)

    execute_sql_file(str(sql_path))


if __name__ == "__main__":
    run_profiling()