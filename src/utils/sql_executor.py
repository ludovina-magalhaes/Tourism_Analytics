from pathlib import Path

import pandas as pd

from src.utils.bigquery_client import get_bigquery_client


def execute_sql_file(file_path: str) -> pd.DataFrame | None:
    """Read and execute a SQL file in BigQuery."""

    path = Path(file_path)

    if not path.is_file():
        raise FileNotFoundError(
            f"SQL file not found: {file_path}"
        )

    sql = path.read_text(encoding="utf-8").strip()

    if not sql:
        raise ValueError(
            f"SQL file is empty: {file_path}"
        )

    client = get_bigquery_client()

    sql = sql.replace("{project_id}", client.project)
    sql = sql.replace("{location}", client.location)

    query_job = client.query(sql)
    results = query_job.result()

    df = None

    if query_job.statement_type == "SELECT":

        df = results.to_dataframe(
            create_bqstorage_client=False
        )

        print(df.to_string(index=False))

    print(f"\nSQL executed successfully: {file_path}")

    return df