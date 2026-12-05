from src.utils.sql_executor import execute_sql_file


def create_datasets() -> None:
    """Create the Data Warehouse datasets."""

    execute_sql_file("sql/setup/create_datasets.sql")


if __name__ == "__main__":
    create_datasets()