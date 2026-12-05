from pathlib import Path
from time import perf_counter

from src.utils.sql_executor import execute_sql_file


CORE_SQL_PATH = Path("sql/core")

CORE_SQL_FILES = [
    "01_nuts_ii.sql",
    "02_nuts_iii.sql",
    "03_distritos.sql",
    "04_concelhos.sql",
    "05_freguesias.sql",
    "06_entidades_gestoras.sql",
    "07_redes_aldeias.sql",
    "08_ert.sql",
    "09_aldeias.sql",
    "10_aldeia_geografia.sql",
]


def build_core() -> None:
    """Build the CORE relational model in dependency order."""

    start_time = perf_counter()

    total_files = len(CORE_SQL_FILES)

    print("=" * 70)
    print("CORE LAYER - BUILD STARTED")
    print("=" * 70)

    # Validate all SQL files before starting transformations
    for file_name in CORE_SQL_FILES:

        sql_path = CORE_SQL_PATH / file_name

        if not sql_path.is_file():
            raise FileNotFoundError(
                f"SQL file not found: {sql_path}"
            )

        if not sql_path.read_text(encoding="utf-8").strip():
            raise ValueError(
                f"SQL file is empty: {sql_path}"
            )

    # Execute transformations in dependency order
    for index, file_name in enumerate(CORE_SQL_FILES, start=1):

        sql_path = CORE_SQL_PATH / file_name

        print(f"\n[{index}/{total_files}] Executing {file_name}")

        execute_sql_file(str(sql_path))

    elapsed_time = perf_counter() - start_time

    print("\n" + "=" * 70)
    print("CORE LAYER - BUILD COMPLETED")
    print(f"SQL files executed: {total_files}/{total_files}")
    print(f"Execution time: {elapsed_time:.2f} seconds")
    print("=" * 70)


if __name__ == "__main__":
    build_core()