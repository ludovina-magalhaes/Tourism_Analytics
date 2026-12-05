import os

from dotenv import load_dotenv
from google.cloud import bigquery

load_dotenv()


def get_bigquery_client() -> bigquery.Client:
    """Create and return an authenticated BigQuery client."""

    project_id = os.getenv("GCP_PROJECT_ID")
    location = os.getenv("BQ_LOCATION")

    if not project_id:
        raise ValueError("GCP_PROJECT_ID is not configured.")

    if not location:
        raise ValueError("BQ_LOCATION is not configured.")

    return bigquery.Client(
        project=project_id,
        location=location
    )