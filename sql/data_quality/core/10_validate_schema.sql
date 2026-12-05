WITH expected_columns AS (

    SELECT *
    FROM UNNEST([

        -- NUTS II

        STRUCT(
            'nuts_ii' AS table_name,
            'nuts_ii_id' AS column_name,
            'STRING' AS data_type,
            'NO' AS is_nullable,
            1 AS ordinal_position
        ),

        ('nuts_ii', 'nome_nuts_ii', 'STRING', 'NO', 2),

        -- NUTS III

        ('nuts_iii', 'nuts_iii_id', 'STRING', 'NO', 1),
        ('nuts_iii', 'nuts_ii_id', 'STRING', 'NO', 2),
        ('nuts_iii', 'nome_nuts_iii', 'STRING', 'NO', 3),

        -- DISTRICTS

        ('distritos', 'distrito_id', 'STRING', 'NO', 1),
        ('distritos', 'nome_distrito', 'STRING', 'NO', 2),

        -- MUNICIPALITIES

        ('concelhos', 'concelho_id', 'STRING', 'NO', 1),
        ('concelhos', 'distrito_id', 'STRING', 'NO', 2),
        ('concelhos', 'nuts_iii_id', 'STRING', 'NO', 3),
        ('concelhos', 'nome_concelho', 'STRING', 'NO', 4),

        -- CIVIL PARISHES

        ('freguesias', 'freguesia_id', 'STRING', 'NO', 1),
        ('freguesias', 'concelho_id', 'STRING', 'NO', 2),
        ('freguesias', 'nome_freguesia', 'STRING', 'NO', 3),

        -- MANAGEMENT ENTITIES

        ('entidades_gestoras', 'entidade_id', 'STRING', 'NO', 1),
        ('entidades_gestoras', 'nome_entidade', 'STRING', 'NO', 2),
        ('entidades_gestoras', 'email', 'STRING', 'YES', 3),
        ('entidades_gestoras', 'website_url', 'STRING', 'YES', 4),
        ('entidades_gestoras', 'endereco_entidade', 'STRING', 'YES', 5),
        ('entidades_gestoras', 'codigo_postal', 'STRING', 'YES', 6),
        ('entidades_gestoras', 'localidade_postal', 'STRING', 'YES', 7),

        -- TOURISM NETWORKS

        ('redes_aldeias', 'rede_id', 'STRING', 'NO', 1),
        ('redes_aldeias', 'nome_rede', 'STRING', 'NO', 2),

        -- REGIONAL TOURISM ENTITIES

        ('ert', 'ert_id', 'STRING', 'NO', 1),
        ('ert', 'nome_ert', 'STRING', 'NO', 2),

        -- MOUNTAIN VILLAGES

        ('aldeias', 'aldeia_id', 'INT64', 'NO', 1),
        ('aldeias', 'entidade_id', 'STRING', 'NO', 2),
        ('aldeias', 'rede_id', 'STRING', 'NO', 3),
        ('aldeias', 'ert_id', 'STRING', 'NO', 4),
        ('aldeias', 'nome_aldeia', 'STRING', 'NO', 5),
        ('aldeias', 'coordinate_x', 'FLOAT64', 'NO', 6),
        ('aldeias', 'coordinate_y', 'FLOAT64', 'NO', 7),
        ('aldeias', 'fiabilidade_geo', 'STRING', 'YES', 8),

        -- GEOGRAPHIC ASSOCIATIONS

        ('aldeia_geografia', 'aldeia_id', 'INT64', 'NO', 1),
        ('aldeia_geografia', 'freguesia_id', 'STRING', 'NO', 2),
        ('aldeia_geografia', 'mapping_method', 'STRING', 'NO', 3),
        ('aldeia_geografia', 'source_url', 'STRING', 'YES', 4)

    ])

),

expected_tables AS (

    SELECT DISTINCT table_name
    FROM expected_columns

),

actual_tables AS (

    SELECT
        table_name,
        table_type

    FROM `{project_id}.core.INFORMATION_SCHEMA.TABLES`

),

actual_columns AS (

    SELECT
        table_name,
        column_name,
        data_type,
        is_nullable,
        ordinal_position

    FROM `{project_id}.core.INFORMATION_SCHEMA.COLUMNS`

    WHERE is_system_defined = 'NO'

),

quality_tests AS (

    -- Missing tables

    SELECT
        'DQ_CORE_69' AS test_id,
        'Missing expected tables' AS test_name,
        COUNT(*) AS failed_records

    FROM expected_tables AS e

    LEFT JOIN actual_tables AS a
        ON e.table_name = a.table_name

    WHERE a.table_name IS NULL

    UNION ALL

    -- Unexpected objects

    SELECT
        'DQ_CORE_70',
        'Unexpected CORE objects',
        COUNT(*)

    FROM actual_tables AS a

    LEFT JOIN expected_tables AS e
        ON a.table_name = e.table_name

    WHERE e.table_name IS NULL

    UNION ALL

    -- Incorrect table types

    SELECT
        'DQ_CORE_71',
        'Incorrect table types',
        COUNT(*)

    FROM actual_tables AS a

    INNER JOIN expected_tables AS e
        ON a.table_name = e.table_name

    WHERE a.table_type != 'BASE TABLE'

    UNION ALL

    -- Missing columns

    SELECT
        'DQ_CORE_72',
        'Missing expected columns',
        COUNT(*)

    FROM expected_columns AS e

    LEFT JOIN actual_columns AS a
        ON e.table_name = a.table_name
        AND e.column_name = a.column_name

    WHERE a.column_name IS NULL

    UNION ALL

    -- Unexpected columns

    SELECT
        'DQ_CORE_73',
        'Unexpected columns',
        COUNT(*)

    FROM actual_columns AS a

    LEFT JOIN expected_columns AS e
        ON a.table_name = e.table_name
        AND a.column_name = e.column_name

    WHERE e.column_name IS NULL

    UNION ALL

    -- Incorrect data types

    SELECT
        'DQ_CORE_74',
        'Incorrect column data types',
        COUNT(*)

    FROM expected_columns AS e

    INNER JOIN actual_columns AS a
        ON e.table_name = a.table_name
        AND e.column_name = a.column_name

    WHERE e.data_type IS DISTINCT FROM a.data_type

    UNION ALL

    -- Incorrect nullability

    SELECT
        'DQ_CORE_75',
        'Incorrect column nullability',
        COUNT(*)

    FROM expected_columns AS e

    INNER JOIN actual_columns AS a
        ON e.table_name = a.table_name
        AND e.column_name = a.column_name

    WHERE e.is_nullable IS DISTINCT FROM a.is_nullable

    UNION ALL

    -- Incorrect column order

    SELECT
        'DQ_CORE_76',
        'Incorrect column ordinal positions',
        COUNT(*)

    FROM expected_columns AS e

    INNER JOIN actual_columns AS a
        ON e.table_name = a.table_name
        AND e.column_name = a.column_name

    WHERE e.ordinal_position
        IS DISTINCT FROM a.ordinal_position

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