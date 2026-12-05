-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Quality
-- Model: stg_aldeias_clean
-- Description: Post-cleaning validation
-- ==================================================

WITH raw_data AS (

    SELECT *
    FROM `{project_id}.raw.aldeias_montanha`

),

staging_data AS (

    SELECT *
    FROM `{project_id}.staging.stg_aldeias_clean`

),

quality_tests AS (

    -- DQ_01: Row count reconciliation

    SELECT
        'DQ_01' AS test_id,
        'RAW vs STAGING row count' AS test_name,

        ABS(
            (SELECT COUNT(*) FROM raw_data)
            -
            (SELECT COUNT(*) FROM staging_data)
        ) AS failed_records

    UNION ALL

    -- DQ_02: Null identifiers

    SELECT
        'DQ_02',
        'Null village identifiers',
        COUNTIF(aldeia_id IS NULL)

    FROM staging_data

    UNION ALL

    -- DQ_03: Duplicate identifiers

    SELECT
        'DQ_03',
        'Duplicate village identifiers',

        COUNT(aldeia_id)
        - COUNT(DISTINCT aldeia_id)

    FROM staging_data

    UNION ALL

    -- DQ_04: Exact duplicate records

    SELECT
        'DQ_04',
        'Exact duplicate records',

        COUNT(*)
        - COUNT(DISTINCT TO_JSON_STRING(t))

    FROM staging_data AS t

    UNION ALL

    -- DQ_05: Required attributes

    SELECT
        'DQ_05',
        'Missing required attributes',

        COUNTIF(
            nome_aldeia IS NULL
            OR freguesia_original IS NULL
            OR concelho_original IS NULL
            OR distrito IS NULL
            OR nuts_iii IS NULL
            OR nuts_ii IS NULL
            OR nome_entidade IS NULL
            OR nome_rede IS NULL
            OR nome_ert IS NULL
        )

    FROM staging_data

    UNION ALL

    -- DQ_06: Empty strings

    SELECT
        'DQ_06',
        'Empty string values',

        COUNTIF(
            TRIM(nome_aldeia) = ''
            OR TRIM(fiabilidade_geo) = ''
            OR TRIM(nome_entidade) = ''
            OR TRIM(email) = ''
            OR TRIM(website_url) = ''
            OR TRIM(endereco_entidade) = ''
            OR TRIM(codigo_postal) = ''
            OR TRIM(localidade_postal) = ''
            OR TRIM(freguesia_original) = ''
            OR TRIM(concelho_original) = ''
            OR TRIM(distrito) = ''
            OR TRIM(nuts_iii) = ''
            OR TRIM(nuts_ii) = ''
            OR TRIM(nome_rede) = ''
            OR TRIM(nome_ert) = ''
        )

    FROM staging_data

    UNION ALL

    -- DQ_07: Village name normalization

    SELECT
        'DQ_07',
        'Invalid village name whitespace',

        COUNTIF(
            nome_aldeia != TRIM(nome_aldeia)
            OR REGEXP_CONTAINS(
                nome_aldeia,
                r'\s{2,}'
            )
        )

    FROM staging_data

    UNION ALL

    -- DQ_08: Email missing markers

    SELECT
        'DQ_08',
        'Unprocessed email missing markers',

        COUNTIF(
            UPPER(TRIM(email))
                IN ('-', 'N/A', 'NA', 'NULL', '')
        )

    FROM staging_data

    UNION ALL

    -- DQ_09: HTML tags in websites

    SELECT
        'DQ_09',
        'HTML tags in website URLs',

        COUNTIF(
            REGEXP_CONTAINS(
                website_url,
                r'<[^>]+>'
            )
        )

    FROM staging_data

    UNION ALL

    -- DQ_10: Website format

    SELECT
        'DQ_10',
        'Invalid website URLs',

        COUNTIF(
            website_url IS NULL
            OR NOT REGEXP_CONTAINS(
                website_url,
                r'(?i)^https?://[^/\s<>"]+[^\s<>"]*$'
            )
        )

    FROM staging_data

    UNION ALL

    -- DQ_11: Postal code format

    SELECT
        'DQ_11',
        'Invalid postal codes',

        COUNTIF(
            codigo_postal IS NULL
            OR NOT REGEXP_CONTAINS(
                codigo_postal,
                r'^[0-9]{4}-[0-9]{3}$'
            )
        )

    FROM staging_data

    UNION ALL

    -- DQ_12: Coordinate validity

    SELECT
        'DQ_12',
        'Invalid spatial coordinates',

        COUNTIF(
            coordinate_x IS NULL
            OR coordinate_y IS NULL
            OR IS_NAN(coordinate_x)
            OR IS_NAN(coordinate_y)
            OR IS_INF(coordinate_x)
            OR IS_INF(coordinate_y)
            OR (
                coordinate_x = 0
                AND coordinate_y = 0
            )
        )

    FROM staging_data

)

SELECT
    test_id,
    test_name,
    failed_records,

    CASE
        WHEN failed_records = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_status,

    CURRENT_TIMESTAMP() AS execution_timestamp

FROM quality_tests

ORDER BY test_id;