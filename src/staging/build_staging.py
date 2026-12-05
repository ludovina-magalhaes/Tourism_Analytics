from src.utils.sql_executor import execute_sql_file


def build_staging() -> None:
    """Build staging models in dependency order."""

    sql_files = [
        "sql/staging/01_stg_aldeias_clean.sql",
        "sql/staging/02_stg_aldeias_montanha.sql",
        "sql/staging/03_stg_entidades_gestoras.sql",
        "sql/staging/04_stg_redes_aldeias.sql",
        "sql/staging/05_stg_ert.sql",
        "sql/staging/06_stg_aldeia_geografia.sql",
        "sql/staging/07_stg_geografia.sql",
    ]

    for sql_file in sql_files:
        execute_sql_file(sql_file)


if __name__ == "__main__":
    build_staging()