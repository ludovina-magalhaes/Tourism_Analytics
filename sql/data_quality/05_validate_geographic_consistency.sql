-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Quality
-- Description: Geographic consistency and
--              functional dependency validation
-- ==================================================

WITH geography AS (

    SELECT *
    FROM `{project_id}.staging.stg_aldeia_geografia`

),

management_entities AS (

    SELECT *
    FROM `{project_id}.staging.stg_aldeias_clean`

),

quality_tests AS (

    -- DQ_39: Municipality -> District

    SELECT
        'DQ_39' AS test_id,
        'Municipality district consistency' AS test_name,
        COUNT(*) AS failed_records

    FROM (

        SELECT concelho

        FROM geography

        GROUP BY concelho

        HAVING COUNT(DISTINCT distrito) > 1

    )

    UNION ALL

    -- DQ_40: Municipality + District -> NUTS III

    SELECT
        'DQ_40',
        'Municipality NUTS III consistency',
        COUNT(*)

    FROM (

        SELECT
            concelho,
            distrito

        FROM geography

        GROUP BY
            concelho,
            distrito

        HAVING COUNT(DISTINCT nuts_iii) > 1

    )

    UNION ALL

    -- DQ_41: NUTS III -> NUTS II

    SELECT
        'DQ_41',
        'NUTS hierarchy consistency',
        COUNT(*)

    FROM (

        SELECT nuts_iii

        FROM geography

        GROUP BY nuts_iii

        HAVING COUNT(DISTINCT nuts_ii) > 1

    )

    UNION ALL

    -- DQ_42: Geographic key -> NUTS III

    SELECT
        'DQ_42',
        'Geographic entity NUTS III consistency',
        COUNT(*)

    FROM (

        SELECT
            freguesia,
            concelho,
            distrito

        FROM geography

        GROUP BY
            freguesia,
            concelho,
            distrito

        HAVING COUNT(DISTINCT nuts_iii) > 1

    )

    UNION ALL

    -- DQ_43: Geographic key -> NUTS II

    SELECT
        'DQ_43',
        'Geographic entity NUTS II consistency',
        COUNT(*)

    FROM (

        SELECT
            freguesia,
            concelho,
            distrito

        FROM geography

        GROUP BY
            freguesia,
            concelho,
            distrito

        HAVING COUNT(DISTINCT nuts_ii) > 1

    )

    UNION ALL

    -- DQ_44: Management entity -> Address

    SELECT
        'DQ_44',
        'Management entity address consistency',
        COUNT(*)

    FROM (

        SELECT nome_entidade

        FROM management_entities

        GROUP BY nome_entidade

        HAVING COUNT(DISTINCT endereco_entidade) > 1

    )

    UNION ALL

    -- DQ_45: Management entity -> Postal code

    SELECT
        'DQ_45',
        'Management entity postal code consistency',
        COUNT(*)

    FROM (

        SELECT nome_entidade

        FROM management_entities

        GROUP BY nome_entidade

        HAVING COUNT(DISTINCT codigo_postal) > 1

    )

    UNION ALL

    -- DQ_46: Management entity -> Postal locality

    SELECT
        'DQ_46',
        'Management entity postal locality consistency',
        COUNT(*)

    FROM (

        SELECT nome_entidade

        FROM management_entities

        GROUP BY nome_entidade

        HAVING COUNT(DISTINCT localidade_postal) > 1

    )

    UNION ALL

    -- DQ_47: Management entity -> Website

    SELECT
        'DQ_47',
        'Management entity website consistency',
        COUNT(*)

    FROM (

        SELECT nome_entidade

        FROM management_entities

        GROUP BY nome_entidade

        HAVING COUNT(DISTINCT website_url) > 1

    )

    UNION ALL

    -- DQ_48: Management entity -> Email

    SELECT
        'DQ_48',
        'Management entity email consistency',
        COUNT(*)

    FROM (

        SELECT nome_entidade

        FROM management_entities

        GROUP BY nome_entidade

        HAVING COUNT(DISTINCT email) > 1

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