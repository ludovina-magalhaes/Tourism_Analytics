import pandas as pd

from src.utils.sql_executor import execute_sql_file


def run_data_quality() -> None:
    """Execute data quality tests and enforce quality gate."""

    sql_files = [
        "sql/data_quality/01_validate_stg_aldeias_clean.sql",
        "sql/data_quality/02_validate_staging_volume.sql",
        "sql/data_quality/03_validate_natural_keys.sql",
        "sql/data_quality/04_validate_referential_integrity.sql",
        "sql/data_quality/05_validate_geographic_consistency.sql",
        "sql/data_quality/06_validate_geographic_mapping.sql",
        "sql/data_quality/07_validate_reference_data.sql",
    ]

    all_results = []

    required_columns = {
        "test_id",
        "test_name",
        "failed_records",
        "test_status",
    }

    for sql_file in sql_files:

        result = execute_sql_file(sql_file)

        if result is None or result.empty:
            raise RuntimeError(
                f"No test results returned: {sql_file}"
            )

        if not required_columns.issubset(result.columns):
            raise RuntimeError(
                f"Invalid test result structure: {sql_file}"
            )

        all_results.append(result)

    quality_results = pd.concat(
        all_results,
        ignore_index=True
    )

    expected_tests = {
        f"DQ_{i:02d}"
        for i in range(1, 65)
    }

    actual_tests = set(quality_results["test_id"])

    if (
        actual_tests != expected_tests
        or quality_results["test_id"].duplicated().any()
    ):
        raise RuntimeError(
            "Missing, unexpected or duplicated quality tests."
        )

    passed_mask = (
        quality_results["test_status"].eq("PASS")
        & quality_results["failed_records"].eq(0)
    ).fillna(False)

    failed_tests = quality_results.loc[~passed_mask]

    total_tests = len(quality_results)
    total_passed = int(passed_mask.sum())
    total_failed = len(failed_tests)

    success_rate = total_passed / total_tests * 100

    print("\n" + "=" * 50)
    print("DATA QUALITY SUMMARY")
    print("=" * 50)

    print(f"Total tests:  {total_tests}")
    print(f"Passed tests: {total_passed}")
    print(f"Failed tests: {total_failed}")
    print(f"Success rate: {success_rate:.2f}%")

    if total_failed > 0:

        print("\nFAILED TESTS:")

        print(
            failed_tests[
                ["test_id", "test_name", "failed_records"]
            ].to_string(index=False)
        )

        raise RuntimeError(
            "QUALITY GATE FAILED. Pipeline execution stopped."
        )

    print("\nQUALITY GATE PASSED")
    print("Data approved for CORE layer.")
    print("=" * 50)


if __name__ == "__main__":
    run_data_quality()