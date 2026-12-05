-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Quality
-- Description: Natural key validation
-- ==================================================

WITH quality_tests AS (

    -- DQ_19: Village null keys

    SELECT
        'DQ_19' AS test_id,
        'Null village natural keys' AS test_name,
        COUNT(*) AS failed_records

    FROM
        `{project_id}.staging.stg_aldeias_montanha`

    WHERE aldeia_id IS NULL

    UNION ALL

    -- DQ_20: Village duplicate keys

    SELECT
        'DQ_20',
        'Duplicate village natural keys',
        COALESCE(SUM(total_records - 1), 0)

    FROM (

        SELECT
            aldeia_id,
            COUNT(*) AS total_records

        FROM
            `{project_id}.staging.stg_aldeias_montanha`

        GROUP BY aldeia_id

        HAVING COUNT(*) > 1

    )

    UNION ALL

    -- DQ_21: Management entity null keys

    SELECT
        'DQ_21',
        'Null management entity natural keys',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_entidades_gestoras`

    WHERE nome_entidade IS NULL

    UNION ALL

    -- DQ_22: Management entity duplicate keys

    SELECT
        'DQ_22',
        'Duplicate management entity natural keys',
        COALESCE(SUM(total_records - 1), 0)

    FROM (

        SELECT
            nome_entidade,
            COUNT(*) AS total_records

        FROM
            `{project_id}.staging.stg_entidades_gestoras`

        GROUP BY nome_entidade

        HAVING COUNT(*) > 1

    )

    UNION ALL

    -- DQ_23: Tourism network null keys

    SELECT
        'DQ_23',
        'Null tourism network natural keys',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_redes_aldeias`

    WHERE nome_rede IS NULL

    UNION ALL

    -- DQ_24: Tourism network duplicate keys

    SELECT
        'DQ_24',
        'Duplicate tourism network natural keys',
        COALESCE(SUM(total_records - 1), 0)

    FROM (

        SELECT
            nome_rede,
            COUNT(*) AS total_records

        FROM
            `{project_id}.staging.stg_redes_aldeias`

        GROUP BY nome_rede

        HAVING COUNT(*) > 1

    )

    UNION ALL

    -- DQ_25: Regional tourism entity null keys

    SELECT
        'DQ_25',
        'Null regional tourism entity natural keys',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_ert`

    WHERE nome_ert IS NULL

    UNION ALL

    -- DQ_26: Regional tourism entity duplicate keys

    SELECT
        'DQ_26',
        'Duplicate regional tourism entity natural keys',
        COALESCE(SUM(total_records - 1), 0)

    FROM (

        SELECT
            nome_ert,
            COUNT(*) AS total_records

        FROM
            `{project_id}.staging.stg_ert`

        GROUP BY nome_ert

        HAVING COUNT(*) > 1

    )

    UNION ALL

    -- DQ_27: Geographic null composite keys

    SELECT
        'DQ_27',
        'Null geographic composite keys',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_geografia`

    WHERE
        freguesia IS NULL
        OR concelho IS NULL
        OR distrito IS NULL

    UNION ALL

    -- DQ_28: Geographic duplicate composite keys

    SELECT
        'DQ_28',
        'Duplicate geographic composite keys',
        COALESCE(SUM(total_records - 1), 0)

    FROM (

        SELECT
            freguesia,
            concelho,
            distrito,
            COUNT(*) AS total_records

        FROM
            `{project_id}.staging.stg_geografia`

        GROUP BY
            freguesia,
            concelho,
            distrito

        HAVING COUNT(*) > 1

    )

    UNION ALL

    -- DQ_29: Geographic association null keys

    SELECT
        'DQ_29',
        'Null geographic association composite keys',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_aldeia_geografia`

    WHERE
        aldeia_id IS NULL
        OR freguesia IS NULL
        OR concelho IS NULL
        OR distrito IS NULL

    UNION ALL

    -- DQ_30: Geographic association duplicate keys

    SELECT
        'DQ_30',
        'Duplicate geographic association composite keys',
        COALESCE(SUM(total_records - 1), 0)

    FROM (

        SELECT
            aldeia_id,
            freguesia,
            concelho,
            distrito,
            COUNT(*) AS total_records

        FROM
            `{project_id}.staging.stg_aldeia_geografia`

        GROUP BY
            aldeia_id,
            freguesia,
            concelho,
            distrito

        HAVING COUNT(*) > 1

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