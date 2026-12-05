import json
from pathlib import Path

from google.cloud import bigquery

from src.utils.bigquery_client import get_bigquery_client


# File paths
CSV_PATH = Path("data/raw/Aldeias_de_Montanha.csv")
SCHEMA_PATH = Path("config/aldeias_schema.json")

# Destination
DATASET_ID = "raw"
TABLE_NAME = "aldeias_montanha"


def load_schema() -> list[bigquery.SchemaField]:
    """Load the BigQuery schema from a JSON file."""

    with SCHEMA_PATH.open(encoding="utf-8") as file:
        schema_config = json.load(file)

    return [
        bigquery.SchemaField.from_api_repr(field)
        for field in schema_config
    ]


def load_raw() -> None:
    """Load the original CSV file into BigQuery RAW."""

    client = get_bigquery_client()

    table_id = f"{client.project}.{DATASET_ID}.{TABLE_NAME}"

    job_config = bigquery.LoadJobConfig(
        schema=load_schema(),
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,
        field_delimiter=",",
        encoding="UTF-8",
        quote_character='"',
        allow_quoted_newlines=True,
        autodetect=False,
        max_bad_records=0,
        create_disposition=bigquery.CreateDisposition.CREATE_IF_NEEDED,
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
    )

    with CSV_PATH.open("rb") as file:
        load_job = client.load_table_from_file(
            file,
            table_id,
            job_config=job_config,
        )

    load_job.result()

    table = client.get_table(table_id)

    print("RAW ingestion completed successfully.")
    print(f"Table: {table_id}")
    print(f"Rows loaded: {load_job.output_rows}")
    print(f"Total rows: {table.num_rows}")
    print(f"Total columns: {len(table.schema)}")


if __name__ == "__main__":
    load_raw()