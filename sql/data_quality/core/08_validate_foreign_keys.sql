WITH quality_tests AS (

    -- NUTS III -> NUTS II

    SELECT
        'DQ_CORE_31' AS test_id,
        'NUTS III null NUTS II foreign keys' AS test_name,
        COUNTIF(nuts_ii_id IS NULL) AS failed_records
    FROM `{project_id}.core.nuts_iii`

    UNION ALL

    SELECT
        'DQ_CORE_32',
        'NUTS III orphan NUTS II references',
        COUNT(*)
    FROM `{project_id}.core.nuts_iii` AS c
    WHERE c.nuts_ii_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.nuts_ii` AS p
          WHERE p.nuts_ii_id = c.nuts_ii_id
      )

    UNION ALL

    -- MUNICIPALITIES -> NUTS III

    SELECT
        'DQ_CORE_33',
        'Municipality null NUTS III foreign keys',
        COUNTIF(nuts_iii_id IS NULL)
    FROM `{project_id}.core.concelhos`

    UNION ALL

    SELECT
        'DQ_CORE_34',
        'Municipality orphan NUTS III references',
        COUNT(*)
    FROM `{project_id}.core.concelhos` AS c
    WHERE c.nuts_iii_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.nuts_iii` AS p
          WHERE p.nuts_iii_id = c.nuts_iii_id
      )

    UNION ALL

    -- MUNICIPALITIES -> DISTRICTS

    SELECT
        'DQ_CORE_35',
        'Municipality null district foreign keys',
        COUNTIF(distrito_id IS NULL)
    FROM `{project_id}.core.concelhos`

    UNION ALL

    SELECT
        'DQ_CORE_36',
        'Municipality orphan district references',
        COUNT(*)
    FROM `{project_id}.core.concelhos` AS c
    WHERE c.distrito_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.distritos` AS p
          WHERE p.distrito_id = c.distrito_id
      )

    UNION ALL

    -- CIVIL PARISHES -> MUNICIPALITIES

    SELECT
        'DQ_CORE_37',
        'Civil parish null municipality foreign keys',
        COUNTIF(concelho_id IS NULL)
    FROM `{project_id}.core.freguesias`

    UNION ALL

    SELECT
        'DQ_CORE_38',
        'Civil parish orphan municipality references',
        COUNT(*)
    FROM `{project_id}.core.freguesias` AS c
    WHERE c.concelho_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.concelhos` AS p
          WHERE p.concelho_id = c.concelho_id
      )

    UNION ALL

    -- VILLAGES -> MANAGEMENT ENTITIES

    SELECT
        'DQ_CORE_39',
        'Village null management entity foreign keys',
        COUNTIF(entidade_id IS NULL)
    FROM `{project_id}.core.aldeias`

    UNION ALL

    SELECT
        'DQ_CORE_40',
        'Village orphan management entity references',
        COUNT(*)
    FROM `{project_id}.core.aldeias` AS c
    WHERE c.entidade_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.entidades_gestoras` AS p
          WHERE p.entidade_id = c.entidade_id
      )

    UNION ALL

    -- VILLAGES -> TOURISM NETWORKS

    SELECT
        'DQ_CORE_41',
        'Village null tourism network foreign keys',
        COUNTIF(rede_id IS NULL)
    FROM `{project_id}.core.aldeias`

    UNION ALL

    SELECT
        'DQ_CORE_42',
        'Village orphan tourism network references',
        COUNT(*)
    FROM `{project_id}.core.aldeias` AS c
    WHERE c.rede_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.redes_aldeias` AS p
          WHERE p.rede_id = c.rede_id
      )

    UNION ALL

    -- VILLAGES -> REGIONAL TOURISM ENTITIES

    SELECT
        'DQ_CORE_43',
        'Village null ERT foreign keys',
        COUNTIF(ert_id IS NULL)
    FROM `{project_id}.core.aldeias`

    UNION ALL

    SELECT
        'DQ_CORE_44',
        'Village orphan ERT references',
        COUNT(*)
    FROM `{project_id}.core.aldeias` AS c
    WHERE c.ert_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.ert` AS p
          WHERE p.ert_id = c.ert_id
      )

    UNION ALL

    -- GEOGRAPHIC ASSOCIATIONS -> VILLAGES

    SELECT
        'DQ_CORE_45',
        'Geographic association null village foreign keys',
        COUNTIF(aldeia_id IS NULL)
    FROM `{project_id}.core.aldeia_geografia`

    UNION ALL

    SELECT
        'DQ_CORE_46',
        'Geographic association orphan village references',
        COUNT(*)
    FROM `{project_id}.core.aldeia_geografia` AS c
    WHERE c.aldeia_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.aldeias` AS p
          WHERE p.aldeia_id = c.aldeia_id
      )

    UNION ALL

    -- GEOGRAPHIC ASSOCIATIONS -> CIVIL PARISHES

    SELECT
        'DQ_CORE_47',
        'Geographic association null parish foreign keys',
        COUNTIF(freguesia_id IS NULL)
    FROM `{project_id}.core.aldeia_geografia`

    UNION ALL

    SELECT
        'DQ_CORE_48',
        'Geographic association orphan parish references',
        COUNT(*)
    FROM `{project_id}.core.aldeia_geografia` AS c
    WHERE c.freguesia_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM `{project_id}.core.freguesias` AS p
          WHERE p.freguesia_id = c.freguesia_id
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