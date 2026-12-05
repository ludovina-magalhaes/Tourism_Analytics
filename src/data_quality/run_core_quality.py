from pathlib import Path
from time import perf_counter

import pandas as pd

from src.utils.sql_executor import execute_sql_file


CORE_QUALITY_PATH = Path("sql/data_quality/core")

CORE_QUALITY_FILES = [
    "06_validate_core_volume.sql",
    "07_validate_primary_keys.sql",
    "08_validate_foreign_keys.sql",
    "09_validate_reconciliation.sql",
    "10_validate_schema.sql",
    "11_validate_constraints.sql",
]

EXPECTED_TEST_IDS = {
    f"DQ_CORE_{number:02d}"
    for number in range(1, 86)
}

REQUIRED_COLUMNS = {
    "test_id",
    "test_name",
    "failed_records",
    "test_status",
    "execution_timestamp",
}


def run_core_quality() -> pd.DataFrame:
    """Execute and validate all CORE data quality tests."""

    start_time = perf_counter()

    all_results = []

    print("=" * 70)
    print("CORE DATA QUALITY - STARTED")
    print("=" * 70)

    # Validate SQL files before execution

    for file_name in CORE_QUALITY_FILES:

        sql_path = CORE_QUALITY_PATH / file_name

        if not sql_path.is_file():
            raise FileNotFoundError(
                f"SQL file not found: {sql_path}"
            )

        if not sql_path.read_text(encoding="utf-8").strip():
            raise ValueError(
                f"SQL file is empty: {sql_path}"
            )

    # Execute quality tests

    for index, file_name in enumerate(
        CORE_QUALITY_FILES,
        start=1
    ):

        sql_path = CORE_QUALITY_PATH / file_name

        print(
            f"\n[{index}/{len(CORE_QUALITY_FILES)}] "
            f"Executing {file_name}"
        )

        result = execute_sql_file(str(sql_path))

        # Validate query results

        if result is None or result.empty:
            raise RuntimeError(
                f"No quality results returned: {file_name}"
            )

        missing_columns = (
            REQUIRED_COLUMNS - set(result.columns)
        )

        if missing_columns:
            raise RuntimeError(
                f"Missing result columns in {file_name}: "
                f"{sorted(missing_columns)}"
            )

        all_results.append(result)

    # Consolidate results

    quality_results = pd.concat(
        all_results,
        ignore_index=True
    )

    # Validate test identifiers

    if quality_results["test_id"].isna().any():
        raise RuntimeError(
            "Null test identifiers detected."
        )

    if quality_results["test_id"].duplicated().any():

        duplicate_ids = quality_results.loc[
            quality_results["test_id"].duplicated(
                keep=False
            ),
            "test_id"
        ].tolist()

        raise RuntimeError(
            f"Duplicate test identifiers: {duplicate_ids}"
        )

    actual_test_ids = set(
        quality_results["test_id"]
    )

    missing_tests = (
        EXPECTED_TEST_IDS - actual_test_ids
    )

    unexpected_tests = (
        actual_test_ids - EXPECTED_TEST_IDS
    )

    if missing_tests or unexpected_tests:
        raise RuntimeError(
            "Invalid CORE test coverage.\n"
            f"Missing tests: {sorted(missing_tests)}\n"
            f"Unexpected tests: {sorted(unexpected_tests)}"
        )

    # Evaluate test results

    passed_mask = (
        quality_results["test_status"].eq("PASS")
        & quality_results["failed_records"].eq(0)
    ).fillna(False)

    failed_results = quality_results.loc[
        ~passed_mask
    ]

    total_tests = len(quality_results)

    passed_tests = int(passed_mask.sum())

    failed_tests = len(failed_results)

    success_rate = (
        passed_tests / total_tests
    ) * 100

    elapsed_time = perf_counter() - start_time

    # Print quality summary

    print("\n" + "=" * 70)
    print("CORE DATA QUALITY - SUMMARY")
    print("=" * 70)

    print(f"Expected tests : {len(EXPECTED_TEST_IDS)}")
    print(f"Executed tests : {total_tests}")
    print(f"Passed tests   : {passed_tests}")
    print(f"Failed tests   : {failed_tests}")
    print(f"Success rate   : {success_rate:.2f}%")
    print(f"Execution time : {elapsed_time:.2f} seconds")

    # Quality Gate decision

    if failed_tests > 0:

        print("\nFAILED QUALITY TESTS:")

        print(
            failed_results[
                [
                    "test_id",
                    "test_name",
                    "failed_records",
                    "test_status",
                ]
            ].to_string(index=False)
        )

        print("\nQUALITY GATE CORE: FAILED")
        print("=" * 70)

        raise RuntimeError(
            "CORE QUALITY GATE FAILED. "
            "Pipeline execution stopped."
        )

    print("\nQUALITY GATE CORE: PASSED")
    print("CORE layer approved for MARTS.")
    print("=" * 70)

    return quality_results


if __name__ == "__main__":
    run_core_quality()