import csv
import json
from pathlib import Path

from google.api_core.exceptions import NotFound

from src.utils.bigquery_client import get_bigquery_client


CSV_PATH = Path("data/raw/Aldeias_de_Montanha.csv")
SCHEMA_PATH = Path("config/aldeias_schema.json")

DATASET_ID = "raw"
TABLE_NAME = "aldeias_montanha"


def validate_raw() -> None:
    """Validate RAW ingestion against the source CSV and schema."""

    results = []

    def check(test_id, description, condition):
        status = "PASS" if condition else "FAIL"

        results.append(condition)

        print(f"{test_id} | {description} | {status}")

    # RAW_01 - Source file existence
    check(
        "RAW_01",
        "Source CSV exists",
        CSV_PATH.is_file()
    )

    if not CSV_PATH.is_file():
        raise FileNotFoundError(CSV_PATH)

    # Read source CSV
    with CSV_PATH.open(
        encoding="utf-8-sig",
        newline=""
    ) as file:
        reader = csv.reader(file)
        headers = next(reader)
        rows = list(reader)

    source_rows = len(rows)
    source_columns = len(headers)

    invalid_rows = sum(
        len(row) != source_columns
        for row in rows
    )

    # RAW_02 - CSV structure
    check(
        "RAW_02",
        "CSV structure is valid",
        invalid_rows == 0
    )

    # Read expected schema
    with SCHEMA_PATH.open(encoding="utf-8") as file:
        expected_schema = json.load(file)

    # BigQuery connection
    client = get_bigquery_client()

    table_id = (
        f"{client.project}.{DATASET_ID}.{TABLE_NAME}"
    )

    # RAW_03 - Destination table existence
    try:
        table = client.get_table(table_id)

        check(
            "RAW_03",
            "RAW table exists",
            True
        )

    except NotFound:
        check(
            "RAW_03",
            "RAW table exists",
            False
        )
        raise

    # Count records in BigQuery
    query = f"""
        SELECT COUNT(*) AS total_rows
        FROM `{table_id}`
    """

    result = next(iter(client.query(query).result()))

    target_rows = result.total_rows
    target_columns = len(table.schema)

    # RAW_04 - Row count
    check(
        "RAW_04",
        f"Row count: CSV={source_rows}, RAW={target_rows}",
        source_rows == target_rows
    )

    # RAW_05 - Column count
    check(
        "RAW_05",
        f"Column count: CSV={source_columns}, RAW={target_columns}",
        source_columns == target_columns == len(expected_schema)
    )

    # RAW_06 - Column names and order
    actual_names = [
        field.name for field in table.schema
    ]

    expected_names = [
        field["name"] for field in expected_schema
    ]

    check(
        "RAW_06",
        "Column names and order match",
        headers == actual_names == expected_names
    )

    # RAW_07 - Data types
    actual_types = [
        field.field_type for field in table.schema
    ]

    expected_types = [
        field["type"] for field in expected_schema
    ]

    check(
        "RAW_07",
        "Data types match expected schema",
        actual_types == expected_types
    )

    # RAW_08 - Field modes
    actual_modes = [
        field.mode for field in table.schema
    ]

    expected_modes = [
        field["mode"] for field in expected_schema
    ]

    check(
        "RAW_08",
        "Field modes match expected schema",
        actual_modes == expected_modes
    )

    # Validation summary
    passed = sum(results)
    failed = len(results) - passed

    print("\n" + "=" * 50)
    print("RAW VALIDATION SUMMARY")
    print("=" * 50)
    print(f"Total tests: {len(results)}")
    print(f"Passed: {passed}")
    print(f"Failed: {failed}")

    if failed > 0:
        raise RuntimeError("RAW validation failed.")

    print("Final status: PASS")


if __name__ == "__main__":
    validate_raw()