-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Quality
-- Description: Staging volume reconciliation
-- ==================================================

WITH source_data AS (

    SELECT *
    FROM `{project_id}.staging.stg_aldeias_clean`

),

volume_tests AS (

    -- DQ_13: Village volume

    SELECT
        'DQ_13' AS test_id,
        'Village volume reconciliation' AS test_name,

        (SELECT COUNT(*) FROM source_data)
            AS expected_records,

        (
            SELECT COUNT(*)
            FROM `{project_id}.staging.stg_aldeias_montanha`
        ) AS actual_records

    UNION ALL

    -- DQ_14: Management entities volume

    SELECT
        'DQ_14',
        'Management entities volume reconciliation',

        (
            SELECT COUNT(DISTINCT nome_entidade)
            FROM source_data
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.staging.stg_entidades_gestoras`
        )

    UNION ALL

    -- DQ_15: Tourism networks volume

    SELECT
        'DQ_15',
        'Tourism networks volume reconciliation',

        (
            SELECT COUNT(DISTINCT nome_rede)
            FROM source_data
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.staging.stg_redes_aldeias`
        )

    UNION ALL

    -- DQ_16: Regional tourism entities volume

    SELECT
        'DQ_16',
        'Regional tourism entities volume reconciliation',

        (
            SELECT COUNT(DISTINCT nome_ert)
            FROM source_data
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.staging.stg_ert`
        )

    UNION ALL

    -- DQ_17: Geographic associations volume

    SELECT
        'DQ_17',
        'Geographic associations volume reconciliation',

        (
            SELECT SUM(
                ARRAY_LENGTH(
                    SPLIT(freguesia_original, ';')
                )
            )
            FROM source_data
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.staging.stg_aldeia_geografia`
        )

    UNION ALL

    -- DQ_18: Geographic entities volume

    SELECT
        'DQ_18',
        'Geographic entities volume reconciliation',

        (
            SELECT COUNT(*)
            FROM (
                SELECT DISTINCT
                    freguesia,
                    concelho,
                    distrito
                FROM
                    `{project_id}.staging.stg_aldeia_geografia`
                WHERE mapping_status = 'RESOLVED'
            )
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.staging.stg_geografia`
        )

)

SELECT
    test_id,
    test_name,
    expected_records,
    actual_records,

    ABS(expected_records - actual_records)
        AS failed_records,

    CASE
        WHEN expected_records = actual_records
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_status,

    CURRENT_TIMESTAMP() AS execution_timestamp

FROM volume_tests

ORDER BY test_id;