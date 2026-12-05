WITH

-- =====================================================
-- STAGING DATA
-- =====================================================

stg_nuts_ii AS (

    SELECT DISTINCT
        nuts_ii AS nome_nuts_ii
    FROM `{project_id}.staging.stg_geografia`

),

stg_nuts_iii AS (

    SELECT DISTINCT
        nuts_iii AS nome_nuts_iii,
        nuts_ii AS nome_nuts_ii
    FROM `{project_id}.staging.stg_geografia`

),

stg_distritos AS (

    SELECT DISTINCT
        distrito AS nome_distrito
    FROM `{project_id}.staging.stg_geografia`

),

stg_concelhos AS (

    SELECT DISTINCT
        concelho AS nome_concelho,
        distrito AS nome_distrito,
        nuts_iii AS nome_nuts_iii
    FROM `{project_id}.staging.stg_geografia`

),

stg_freguesias AS (

    SELECT DISTINCT
        freguesia AS nome_freguesia,
        concelho AS nome_concelho,
        distrito AS nome_distrito
    FROM `{project_id}.staging.stg_geografia`

),

stg_entidades AS (

    SELECT
        nome_entidade,
        email,
        website_url,
        endereco_entidade,
        codigo_postal,
        localidade_postal
    FROM `{project_id}.staging.stg_entidades_gestoras`

),

stg_redes AS (

    SELECT nome_rede
    FROM `{project_id}.staging.stg_redes_aldeias`

),

stg_ert AS (

    SELECT nome_ert
    FROM `{project_id}.staging.stg_ert`

),

stg_aldeias AS (

    SELECT
        aldeia_id,
        nome_aldeia,
        coordinate_x,
        coordinate_y,
        fiabilidade_geo,
        nome_entidade,
        nome_rede,
        nome_ert
    FROM `{project_id}.staging.stg_aldeias_clean`

),

stg_associations AS (

    SELECT
        aldeia_id,
        freguesia AS nome_freguesia,
        concelho AS nome_concelho,
        distrito AS nome_distrito,
        mapping_method,
        source_url
    FROM `{project_id}.staging.stg_aldeia_geografia`

),

-- =====================================================
-- CORE DATA
-- =====================================================

core_nuts_ii AS (

    SELECT nome_nuts_ii
    FROM `{project_id}.core.nuts_ii`

),

core_nuts_iii AS (

    SELECT
        n3.nome_nuts_iii,
        n2.nome_nuts_ii
    FROM `{project_id}.core.nuts_iii` AS n3

    LEFT JOIN `{project_id}.core.nuts_ii` AS n2
        ON n3.nuts_ii_id = n2.nuts_ii_id

),

core_distritos AS (

    SELECT nome_distrito
    FROM `{project_id}.core.distritos`

),

core_concelhos AS (

    SELECT
        c.nome_concelho,
        d.nome_distrito,
        n3.nome_nuts_iii

    FROM `{project_id}.core.concelhos` AS c

    LEFT JOIN `{project_id}.core.distritos` AS d
        ON c.distrito_id = d.distrito_id

    LEFT JOIN `{project_id}.core.nuts_iii` AS n3
        ON c.nuts_iii_id = n3.nuts_iii_id

),

core_freguesias AS (

    SELECT
        f.nome_freguesia,
        c.nome_concelho,
        d.nome_distrito

    FROM `{project_id}.core.freguesias` AS f

    LEFT JOIN `{project_id}.core.concelhos` AS c
        ON f.concelho_id = c.concelho_id

    LEFT JOIN `{project_id}.core.distritos` AS d
        ON c.distrito_id = d.distrito_id

),

core_entidades AS (

    SELECT
        nome_entidade,
        email,
        website_url,
        endereco_entidade,
        codigo_postal,
        localidade_postal
    FROM `{project_id}.core.entidades_gestoras`

),

core_redes AS (

    SELECT nome_rede
    FROM `{project_id}.core.redes_aldeias`

),

core_ert AS (

    SELECT nome_ert
    FROM `{project_id}.core.ert`

),

core_aldeias AS (

    SELECT
        a.aldeia_id,
        a.nome_aldeia,
        a.coordinate_x,
        a.coordinate_y,
        a.fiabilidade_geo,
        e.nome_entidade,
        r.nome_rede,
        t.nome_ert

    FROM `{project_id}.core.aldeias` AS a

    LEFT JOIN `{project_id}.core.entidades_gestoras` AS e
        ON a.entidade_id = e.entidade_id

    LEFT JOIN `{project_id}.core.redes_aldeias` AS r
        ON a.rede_id = r.rede_id

    LEFT JOIN `{project_id}.core.ert` AS t
        ON a.ert_id = t.ert_id

),

core_associations AS (

    SELECT
        ag.aldeia_id,
        f.nome_freguesia,
        c.nome_concelho,
        d.nome_distrito,
        ag.mapping_method,
        ag.source_url

    FROM `{project_id}.core.aldeia_geografia` AS ag

    LEFT JOIN `{project_id}.core.freguesias` AS f
        ON ag.freguesia_id = f.freguesia_id

    LEFT JOIN `{project_id}.core.concelhos` AS c
        ON f.concelho_id = c.concelho_id

    LEFT JOIN `{project_id}.core.distritos` AS d
        ON c.distrito_id = d.distrito_id

),

-- =====================================================
-- RECONCILIATION TESTS
-- =====================================================

quality_tests AS (

    SELECT
        'DQ_CORE_49' AS test_id,
        'NUTS II missing or changed records' AS test_name,
        COUNT(*) AS failed_records
    FROM (
        SELECT * FROM stg_nuts_ii
        EXCEPT DISTINCT
        SELECT * FROM core_nuts_ii
    )

    UNION ALL

    SELECT
        'DQ_CORE_50',
        'NUTS II unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_nuts_ii
        EXCEPT DISTINCT
        SELECT * FROM stg_nuts_ii
    )

    UNION ALL

    SELECT
        'DQ_CORE_51',
        'NUTS III missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_nuts_iii
        EXCEPT DISTINCT
        SELECT * FROM core_nuts_iii
    )

    UNION ALL

    SELECT
        'DQ_CORE_52',
        'NUTS III unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_nuts_iii
        EXCEPT DISTINCT
        SELECT * FROM stg_nuts_iii
    )

    UNION ALL

    SELECT
        'DQ_CORE_53',
        'District missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_distritos
        EXCEPT DISTINCT
        SELECT * FROM core_distritos
    )

    UNION ALL

    SELECT
        'DQ_CORE_54',
        'District unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_distritos
        EXCEPT DISTINCT
        SELECT * FROM stg_distritos
    )

    UNION ALL

    SELECT
        'DQ_CORE_55',
        'Municipality missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_concelhos
        EXCEPT DISTINCT
        SELECT * FROM core_concelhos
    )

    UNION ALL

    SELECT
        'DQ_CORE_56',
        'Municipality unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_concelhos
        EXCEPT DISTINCT
        SELECT * FROM stg_concelhos
    )

    UNION ALL

    SELECT
        'DQ_CORE_57',
        'Civil parish missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_freguesias
        EXCEPT DISTINCT
        SELECT * FROM core_freguesias
    )

    UNION ALL

    SELECT
        'DQ_CORE_58',
        'Civil parish unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_freguesias
        EXCEPT DISTINCT
        SELECT * FROM stg_freguesias
    )

    UNION ALL

    SELECT
        'DQ_CORE_59',
        'Management entity missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_entidades
        EXCEPT DISTINCT
        SELECT * FROM core_entidades
    )

    UNION ALL

    SELECT
        'DQ_CORE_60',
        'Management entity unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_entidades
        EXCEPT DISTINCT
        SELECT * FROM stg_entidades
    )

    UNION ALL

    SELECT
        'DQ_CORE_61',
        'Tourism network missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_redes
        EXCEPT DISTINCT
        SELECT * FROM core_redes
    )

    UNION ALL

    SELECT
        'DQ_CORE_62',
        'Tourism network unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_redes
        EXCEPT DISTINCT
        SELECT * FROM stg_redes
    )

    UNION ALL

    SELECT
        'DQ_CORE_63',
        'ERT missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_ert
        EXCEPT DISTINCT
        SELECT * FROM core_ert
    )

    UNION ALL

    SELECT
        'DQ_CORE_64',
        'ERT unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_ert
        EXCEPT DISTINCT
        SELECT * FROM stg_ert
    )

    UNION ALL

    SELECT
        'DQ_CORE_65',
        'Village missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_aldeias
        EXCEPT DISTINCT
        SELECT * FROM core_aldeias
    )

    UNION ALL

    SELECT
        'DQ_CORE_66',
        'Village unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_aldeias
        EXCEPT DISTINCT
        SELECT * FROM stg_aldeias
    )

    UNION ALL

    SELECT
        'DQ_CORE_67',
        'Geographic association missing or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM stg_associations
        EXCEPT DISTINCT
        SELECT * FROM core_associations
    )

    UNION ALL

    SELECT
        'DQ_CORE_68',
        'Geographic association unexpected or changed records',
        COUNT(*)
    FROM (
        SELECT * FROM core_associations
        EXCEPT DISTINCT
        SELECT * FROM stg_associations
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