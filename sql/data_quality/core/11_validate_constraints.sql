WITH

-- =====================================================
-- EXPECTED PRIMARY KEYS
-- =====================================================

expected_pk AS (

    SELECT *
    FROM UNNEST(
        ARRAY<STRUCT<
            table_name STRING,
            column_name STRING,
            ordinal_position INT64
        >>[

            ('nuts_ii', 'nuts_ii_id', 1),
            ('nuts_iii', 'nuts_iii_id', 1),
            ('distritos', 'distrito_id', 1),
            ('concelhos', 'concelho_id', 1),
            ('freguesias', 'freguesia_id', 1),
            ('entidades_gestoras', 'entidade_id', 1),
            ('redes_aldeias', 'rede_id', 1),
            ('ert', 'ert_id', 1),
            ('aldeias', 'aldeia_id', 1),
            ('aldeia_geografia', 'aldeia_id', 1),
            ('aldeia_geografia', 'freguesia_id', 2)

        ]
    )

),

-- =====================================================
-- EXPECTED FOREIGN KEYS
-- =====================================================

expected_fk AS (

    SELECT *
    FROM UNNEST(
        ARRAY<STRUCT<
            table_name STRING,
            column_name STRING,
            referenced_catalog STRING,
            referenced_schema STRING,
            referenced_table STRING,
            referenced_column STRING
        >>[

            ('nuts_iii', 'nuts_ii_id',
             '{project_id}', 'core',
             'nuts_ii', 'nuts_ii_id'),

            ('concelhos', 'nuts_iii_id',
             '{project_id}', 'core',
             'nuts_iii', 'nuts_iii_id'),

            ('concelhos', 'distrito_id',
             '{project_id}', 'core',
             'distritos', 'distrito_id'),

            ('freguesias', 'concelho_id',
             '{project_id}', 'core',
             'concelhos', 'concelho_id'),

            ('aldeias', 'entidade_id',
             '{project_id}', 'core',
             'entidades_gestoras', 'entidade_id'),

            ('aldeias', 'rede_id',
             '{project_id}', 'core',
             'redes_aldeias', 'rede_id'),

            ('aldeias', 'ert_id',
             '{project_id}', 'core',
             'ert', 'ert_id'),

            ('aldeia_geografia', 'aldeia_id',
             '{project_id}', 'core',
             'aldeias', 'aldeia_id'),

            ('aldeia_geografia', 'freguesia_id',
             '{project_id}', 'core',
             'freguesias', 'freguesia_id')

        ]
    )

),

-- =====================================================
-- BIGQUERY METADATA
-- =====================================================

table_constraints AS (

    SELECT *
    FROM `{project_id}.core.INFORMATION_SCHEMA.TABLE_CONSTRAINTS`

),

key_columns AS (

    SELECT *
    FROM `{project_id}.core.INFORMATION_SCHEMA.KEY_COLUMN_USAGE`

),

constraint_columns AS (

    SELECT *
    FROM `{project_id}.core.INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE`

),

-- =====================================================
-- ACTUAL PRIMARY KEYS
-- =====================================================

actual_pk_tables AS (

    SELECT table_name
    FROM table_constraints
    WHERE constraint_type = 'PRIMARY KEY'

),

actual_pk AS (

    SELECT
        tc.table_name,
        k.column_name,
        k.ordinal_position

    FROM table_constraints AS tc

    INNER JOIN key_columns AS k
        ON tc.constraint_catalog = k.constraint_catalog
        AND tc.constraint_schema = k.constraint_schema
        AND tc.constraint_name = k.constraint_name
        AND tc.table_name = k.table_name

    WHERE tc.constraint_type = 'PRIMARY KEY'

),

-- =====================================================
-- ACTUAL FOREIGN KEYS
-- =====================================================

actual_fk AS (

    SELECT
        tc.table_name,
        k.column_name,
        r.table_catalog AS referenced_catalog,
        r.table_schema AS referenced_schema,
        r.table_name AS referenced_table,
        r.column_name AS referenced_column

    FROM table_constraints AS tc

    INNER JOIN key_columns AS k
        ON tc.constraint_catalog = k.constraint_catalog
        AND tc.constraint_schema = k.constraint_schema
        AND tc.constraint_name = k.constraint_name
        AND tc.table_name = k.table_name

    INNER JOIN constraint_columns AS r
        ON tc.constraint_catalog = r.constraint_catalog
        AND tc.constraint_schema = r.constraint_schema
        AND tc.constraint_name = r.constraint_name

    WHERE tc.constraint_type = 'FOREIGN KEY'

),

-- =====================================================
-- QUALITY TESTS
-- =====================================================

quality_tests AS (

    -- Missing primary keys

    SELECT
        'DQ_CORE_77' AS test_id,
        'Missing primary keys' AS test_name,
        COUNT(*) AS failed_records

    FROM (
        SELECT DISTINCT table_name
        FROM expected_pk

        EXCEPT DISTINCT

        SELECT table_name
        FROM actual_pk_tables
    )

    UNION ALL

    -- Unexpected primary keys

    SELECT
        'DQ_CORE_78',
        'Unexpected primary keys',
        COUNT(*)

    FROM (
        SELECT table_name
        FROM actual_pk_tables

        EXCEPT DISTINCT

        SELECT DISTINCT table_name
        FROM expected_pk
    )

    UNION ALL

    -- Missing primary key columns

    SELECT
        'DQ_CORE_79',
        'Missing primary key columns or positions',
        COUNT(*)

    FROM (
        SELECT * FROM expected_pk

        EXCEPT DISTINCT

        SELECT * FROM actual_pk
    )

    UNION ALL

    -- Unexpected primary key columns

    SELECT
        'DQ_CORE_80',
        'Unexpected primary key columns or positions',
        COUNT(*)

    FROM (
        SELECT * FROM actual_pk

        EXCEPT DISTINCT

        SELECT * FROM expected_pk
    )

    UNION ALL

    -- Missing foreign keys

    SELECT
        'DQ_CORE_81',
        'Missing foreign key relationships',
        COUNT(*)

    FROM (
        SELECT * FROM expected_fk

        EXCEPT DISTINCT

        SELECT * FROM actual_fk
    )

    UNION ALL

    -- Unexpected foreign keys

    SELECT
        'DQ_CORE_82',
        'Unexpected foreign key relationships',
        COUNT(*)

    FROM (
        SELECT * FROM actual_fk

        EXCEPT DISTINCT

        SELECT * FROM expected_fk
    )

    UNION ALL

    -- Incorrect enforcement configuration

    SELECT
        'DQ_CORE_83',
        'Incorrect constraint enforcement',
        COUNT(*)

    FROM table_constraints

    WHERE constraint_type IN (
        'PRIMARY KEY',
        'FOREIGN KEY'
    )
    AND enforced IS DISTINCT FROM 'NO'

    UNION ALL

    -- Primary key count

    SELECT
        'DQ_CORE_84',
        'Incorrect primary key count',

        ABS(
            (
                SELECT COUNT(DISTINCT table_name)
                FROM expected_pk
            )
            -
            (
                SELECT COUNT(*)
                FROM actual_pk_tables
            )
        )

    UNION ALL

    -- Foreign key count

    SELECT
        'DQ_CORE_85',
        'Incorrect foreign key count',

        ABS(
            (
                SELECT COUNT(*)
                FROM expected_fk
            )
            -
            (
                SELECT COUNT(*)
                FROM table_constraints
                WHERE constraint_type = 'FOREIGN KEY'
            )
        )

)

SELECT
    test_id,
    test_name,
    failed_records,

    CASE
        WHEN failed_records = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_status,

    CURRENT_TIMESTAMP() AS execution_timestamp

FROM quality_tests

ORDER BY test_id;