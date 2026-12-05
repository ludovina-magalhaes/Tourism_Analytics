import unittest
from unittest.mock import patch

import pandas as pd

from src.data_quality.run_data_quality import run_data_quality


class TestQualityGate(unittest.TestCase):

    @staticmethod
    def create_mock_results(failed_test=None):

        test_groups = [
            (1, 12),
            (13, 18),
            (19, 30),
            (31, 38),
            (39, 48),
            (49, 56),
            (57, 64),
        ]

        results = []

        for start, end in test_groups:

            records = []

            for number in range(start, end + 1):

                test_id = f"DQ_{number:02d}"
                has_failed = test_id == failed_test

                records.append({
                    "test_id": test_id,
                    "test_name": f"Simulated test {test_id}",
                    "failed_records": 1 if has_failed else 0,
                    "test_status": "FAIL" if has_failed else "PASS",
                })

            results.append(pd.DataFrame(records))

        return results

    @patch(
        "src.data_quality.run_data_quality.execute_sql_file"
    )
    def test_quality_gate_pass(self, mock_execute):

        mock_execute.side_effect = self.create_mock_results()

        run_data_quality()

        self.assertEqual(mock_execute.call_count, 7)

    @patch(
        "src.data_quality.run_data_quality.execute_sql_file"
    )
    def test_quality_gate_fail(self, mock_execute):

        mock_execute.side_effect = self.create_mock_results(
            failed_test="DQ_02"
        )

        with self.assertRaisesRegex(
            RuntimeError,
            "QUALITY GATE FAILED"
        ):
            run_data_quality()


if __name__ == "__main__":
    unittest.main()