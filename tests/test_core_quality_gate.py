import unittest
from unittest.mock import patch

import pandas as pd

from src.data_quality.run_core_quality import run_core_quality


class TestCoreQualityGate(unittest.TestCase):

    def setUp(self):
        """Prepare simulated SQL quality results."""

        self.test_groups = [
            (1, 10),
            (11, 30),
            (31, 48),
            (49, 68),
            (69, 76),
            (77, 85),
        ]

        self.mock_results = [
            self.create_quality_results(start, end)
            for start, end in self.test_groups
        ]

    @staticmethod
    def create_quality_results(start, end):
        """Create a simulated DataFrame of passed tests."""

        return pd.DataFrame([
            {
                "test_id": f"DQ_CORE_{number:02d}",
                "test_name": f"Quality test {number}",
                "failed_records": 0,
                "test_status": "PASS",
                "execution_timestamp": pd.Timestamp.now(
                    tz="UTC"
                ),
            }
            for number in range(start, end + 1)
        ])

    # ==================================================
    # TEST 01 - ALL TESTS PASSED
    # ==================================================

    @patch(
        "src.data_quality.run_core_quality.execute_sql_file"
    )
    def test_01_all_tests_passed(self, mock_execute):

        mock_execute.side_effect = self.mock_results

        result = run_core_quality()

        self.assertEqual(len(result), 85)

        self.assertTrue(
            result["test_status"].eq("PASS").all()
        )

        self.assertTrue(
            result["failed_records"].eq(0).all()
        )

        self.assertEqual(mock_execute.call_count, 6)

    # ==================================================
    # TEST 02 - QUALITY TEST FAILED
    # ==================================================

    @patch(
        "src.data_quality.run_core_quality.execute_sql_file"
    )
    def test_02_quality_test_failed(self, mock_execute):

        self.mock_results[0].loc[
            0, "failed_records"
        ] = 1

        self.mock_results[0].loc[
            0, "test_status"
        ] = "FAIL"

        mock_execute.side_effect = self.mock_results

        with self.assertRaisesRegex(
            RuntimeError,
            "CORE QUALITY GATE FAILED"
        ):
            run_core_quality()

    # ==================================================
    # TEST 03 - MISSING TEST
    # ==================================================

    @patch(
        "src.data_quality.run_core_quality.execute_sql_file"
    )
    def test_03_missing_test(self, mock_execute):

        self.mock_results[0] = (
            self.mock_results[0].iloc[1:].copy()
        )

        mock_execute.side_effect = self.mock_results

        with self.assertRaisesRegex(
            RuntimeError,
            "Invalid CORE test coverage"
        ):
            run_core_quality()

    # ==================================================
    # TEST 04 - DUPLICATE TEST IDENTIFIER
    # ==================================================

    @patch(
        "src.data_quality.run_core_quality.execute_sql_file"
    )
    def test_04_duplicate_test_id(self, mock_execute):

        self.mock_results[0].loc[
            1, "test_id"
        ] = "DQ_CORE_01"

        mock_execute.side_effect = self.mock_results

        with self.assertRaisesRegex(
            RuntimeError,
            "Duplicate test identifiers"
        ):
            run_core_quality()

    # ==================================================
    # TEST 05 - EMPTY QUERY RESULTS
    # ==================================================

    @patch(
        "src.data_quality.run_core_quality.execute_sql_file"
    )
    def test_05_empty_results(self, mock_execute):

        self.mock_results[0] = pd.DataFrame()

        mock_execute.side_effect = self.mock_results

        with self.assertRaisesRegex(
            RuntimeError,
            "No quality results returned"
        ):
            run_core_quality()

        self.assertEqual(mock_execute.call_count, 1)

    # ==================================================
    # TEST 06 - MISSING REQUIRED COLUMN
    # ==================================================

    @patch(
        "src.data_quality.run_core_quality.execute_sql_file"
    )
    def test_06_missing_column(self, mock_execute):

        self.mock_results[0] = (
            self.mock_results[0].drop(
                columns=["test_status"]
            )
        )

        mock_execute.side_effect = self.mock_results

        with self.assertRaisesRegex(
            RuntimeError,
            "Missing result columns"
        ):
            run_core_quality()

        self.assertEqual(mock_execute.call_count, 1)


if __name__ == "__main__":
    unittest.main()