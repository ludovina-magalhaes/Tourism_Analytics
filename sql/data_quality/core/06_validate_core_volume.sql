WITH geography AS (

    SELECT *
    FROM `{project_id}.staging.stg_geografia`

),

volume_tests AS (

    -- DQ_CORE_01: NUTS II volume

    SELECT
        'DQ_CORE_01' AS test_id,
        'NUTS II volume validation' AS test_name,

        (
            SELECT COUNT(DISTINCT nuts_ii)
            FROM geography
        ) AS expected_records,

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.nuts_ii`
        ) AS actual_records

    UNION ALL

    -- DQ_CORE_02: NUTS III volume

    SELECT
        'DQ_CORE_02',
        'NUTS III volume validation',

        (
            SELECT COUNT(DISTINCT nuts_iii)
            FROM geography
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.nuts_iii`
        )

    UNION ALL

    -- DQ_CORE_03: District volume

    SELECT
        'DQ_CORE_03',
        'District volume validation',

        (
            SELECT COUNT(DISTINCT distrito)
            FROM geography
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.distritos`
        )

    UNION ALL

    -- DQ_CORE_04: Municipality volume

    SELECT
        'DQ_CORE_04',
        'Municipality volume validation',

        (
            SELECT COUNT(*)
            FROM (
                SELECT DISTINCT
                    concelho,
                    distrito
                FROM geography
            )
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.concelhos`
        )

    UNION ALL

    -- DQ_CORE_05: Civil parish volume

    SELECT
        'DQ_CORE_05',
        'Civil parish volume validation',

        (
            SELECT COUNT(*)
            FROM (
                SELECT DISTINCT
                    freguesia,
                    concelho,
                    distrito
                FROM geography
            )
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.freguesias`
        )

    UNION ALL

    -- DQ_CORE_06: Management entity volume

    SELECT
        'DQ_CORE_06',
        'Management entity volume validation',

        (
            SELECT COUNT(DISTINCT nome_entidade)
            FROM `{project_id}.staging.stg_entidades_gestoras`
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.entidades_gestoras`
        )

    UNION ALL

    -- DQ_CORE_07: Tourism network volume

    SELECT
        'DQ_CORE_07',
        'Tourism network volume validation',

        (
            SELECT COUNT(DISTINCT nome_rede)
            FROM `{project_id}.staging.stg_redes_aldeias`
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.redes_aldeias`
        )

    UNION ALL

    -- DQ_CORE_08: Regional tourism entity volume

    SELECT
        'DQ_CORE_08',
        'Regional tourism entity volume validation',

        (
            SELECT COUNT(DISTINCT nome_ert)
            FROM `{project_id}.staging.stg_ert`
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.ert`
        )

    UNION ALL

    -- DQ_CORE_09: Mountain village volume

    SELECT
        'DQ_CORE_09',
        'Mountain village volume validation',

        (
            SELECT COUNT(DISTINCT aldeia_id)
            FROM `{project_id}.staging.stg_aldeias_montanha`
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.aldeias`
        )

    UNION ALL

    -- DQ_CORE_10: Geographic association volume

    SELECT
        'DQ_CORE_10',
        'Geographic association volume validation',

        (
            SELECT COUNT(*)
            FROM `{project_id}.staging.stg_aldeia_geografia`
        ),

        (
            SELECT COUNT(*)
            FROM `{project_id}.core.aldeia_geografia`
        )

)

SELECT
    test_id,
    test_name,
    expected_records,
    actual_records,

    ABS(
        expected_records - actual_records
    ) AS failed_records,

    CASE
        WHEN expected_records = actual_records
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_status,

    CURRENT_TIMESTAMP() AS execution_timestamp

FROM volume_tests

ORDER BY test_id;