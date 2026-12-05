WITH quality_tests AS (

    -- NUTS II

    SELECT
        'DQ_CORE_11' AS test_id,
        'NUTS II null primary keys' AS test_name,
        COUNTIF(nuts_ii_id IS NULL) AS failed_records
    FROM `{project_id}.core.nuts_ii`

    UNION ALL

    SELECT
        'DQ_CORE_12',
        'NUTS II duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT nuts_ii_id, COUNT(*) AS total_records
        FROM `{project_id}.core.nuts_ii`
        GROUP BY nuts_ii_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- NUTS III

    SELECT
        'DQ_CORE_13',
        'NUTS III null primary keys',
        COUNTIF(nuts_iii_id IS NULL)
    FROM `{project_id}.core.nuts_iii`

    UNION ALL

    SELECT
        'DQ_CORE_14',
        'NUTS III duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT nuts_iii_id, COUNT(*) AS total_records
        FROM `{project_id}.core.nuts_iii`
        GROUP BY nuts_iii_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- DISTRICTS

    SELECT
        'DQ_CORE_15',
        'District null primary keys',
        COUNTIF(distrito_id IS NULL)
    FROM `{project_id}.core.distritos`

    UNION ALL

    SELECT
        'DQ_CORE_16',
        'District duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT distrito_id, COUNT(*) AS total_records
        FROM `{project_id}.core.distritos`
        GROUP BY distrito_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- MUNICIPALITIES

    SELECT
        'DQ_CORE_17',
        'Municipality null primary keys',
        COUNTIF(concelho_id IS NULL)
    FROM `{project_id}.core.concelhos`

    UNION ALL

    SELECT
        'DQ_CORE_18',
        'Municipality duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT concelho_id, COUNT(*) AS total_records
        FROM `{project_id}.core.concelhos`
        GROUP BY concelho_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- CIVIL PARISHES

    SELECT
        'DQ_CORE_19',
        'Civil parish null primary keys',
        COUNTIF(freguesia_id IS NULL)
    FROM `{project_id}.core.freguesias`

    UNION ALL

    SELECT
        'DQ_CORE_20',
        'Civil parish duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT freguesia_id, COUNT(*) AS total_records
        FROM `{project_id}.core.freguesias`
        GROUP BY freguesia_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- MANAGEMENT ENTITIES

    SELECT
        'DQ_CORE_21',
        'Management entity null primary keys',
        COUNTIF(entidade_id IS NULL)
    FROM `{project_id}.core.entidades_gestoras`

    UNION ALL

    SELECT
        'DQ_CORE_22',
        'Management entity duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT entidade_id, COUNT(*) AS total_records
        FROM `{project_id}.core.entidades_gestoras`
        GROUP BY entidade_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- TOURISM NETWORKS

    SELECT
        'DQ_CORE_23',
        'Tourism network null primary keys',
        COUNTIF(rede_id IS NULL)
    FROM `{project_id}.core.redes_aldeias`

    UNION ALL

    SELECT
        'DQ_CORE_24',
        'Tourism network duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT rede_id, COUNT(*) AS total_records
        FROM `{project_id}.core.redes_aldeias`
        GROUP BY rede_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- REGIONAL TOURISM ENTITIES

    SELECT
        'DQ_CORE_25',
        'Regional tourism entity null primary keys',
        COUNTIF(ert_id IS NULL)
    FROM `{project_id}.core.ert`

    UNION ALL

    SELECT
        'DQ_CORE_26',
        'Regional tourism entity duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT ert_id, COUNT(*) AS total_records
        FROM `{project_id}.core.ert`
        GROUP BY ert_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- MOUNTAIN VILLAGES

    SELECT
        'DQ_CORE_27',
        'Mountain village null primary keys',
        COUNTIF(aldeia_id IS NULL)
    FROM `{project_id}.core.aldeias`

    UNION ALL

    SELECT
        'DQ_CORE_28',
        'Mountain village duplicate primary keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT aldeia_id, COUNT(*) AS total_records
        FROM `{project_id}.core.aldeias`
        GROUP BY aldeia_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    -- GEOGRAPHIC ASSOCIATIONS

    SELECT
        'DQ_CORE_29',
        'Geographic association null composite keys',
        COUNTIF(
            aldeia_id IS NULL
            OR freguesia_id IS NULL
        )
    FROM `{project_id}.core.aldeia_geografia`

    UNION ALL

    SELECT
        'DQ_CORE_30',
        'Geographic association duplicate composite keys',
        COALESCE(SUM(total_records - 1), 0)
    FROM (
        SELECT
            aldeia_id,
            freguesia_id,
            COUNT(*) AS total_records
        FROM `{project_id}.core.aldeia_geografia`
        GROUP BY
            aldeia_id,
            freguesia_id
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