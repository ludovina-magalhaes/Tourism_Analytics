-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Quality
-- Description: Referential integrity validation
-- ==================================================

WITH quality_tests AS (

    -- DQ_31: Missing village references

    SELECT
        'DQ_31' AS test_id,
        'Missing village references' AS test_name,
        COUNT(*) AS failed_records

    FROM
        `{project_id}.staging.stg_aldeias_clean` AS c

    LEFT JOIN
        `{project_id}.staging.stg_aldeias_montanha` AS a
        ON c.aldeia_id = a.aldeia_id

    WHERE a.aldeia_id IS NULL

    UNION ALL

    -- DQ_32: Missing management entity references

    SELECT
        'DQ_32',
        'Missing management entity references',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_aldeias_clean` AS c

    LEFT JOIN
        `{project_id}.staging.stg_entidades_gestoras` AS e
        ON c.nome_entidade = e.nome_entidade

    WHERE e.nome_entidade IS NULL

    UNION ALL

    -- DQ_33: Missing tourism network references

    SELECT
        'DQ_33',
        'Missing tourism network references',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_aldeias_clean` AS c

    LEFT JOIN
        `{project_id}.staging.stg_redes_aldeias` AS r
        ON c.nome_rede = r.nome_rede

    WHERE r.nome_rede IS NULL

    UNION ALL

    -- DQ_34: Missing regional tourism entity references

    SELECT
        'DQ_34',
        'Missing regional tourism entity references',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_aldeias_clean` AS c

    LEFT JOIN
        `{project_id}.staging.stg_ert` AS e
        ON c.nome_ert = e.nome_ert

    WHERE e.nome_ert IS NULL

    UNION ALL

    -- DQ_35: Orphan village associations

    SELECT
        'DQ_35',
        'Orphan village associations',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_aldeia_geografia` AS ag

    LEFT JOIN
        `{project_id}.staging.stg_aldeias_montanha` AS a
        ON ag.aldeia_id = a.aldeia_id

    WHERE a.aldeia_id IS NULL

    UNION ALL

    -- DQ_36: Orphan geographic associations

    SELECT
        'DQ_36',
        'Orphan geographic associations',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_aldeia_geografia` AS ag

    LEFT JOIN
        `{project_id}.staging.stg_geografia` AS g
        ON ag.freguesia = g.freguesia
        AND ag.concelho = g.concelho
        AND ag.distrito = g.distrito

    WHERE g.freguesia IS NULL

    UNION ALL

    -- DQ_37: Villages without geographic associations

    SELECT
        'DQ_37',
        'Villages without geographic associations',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_aldeias_montanha` AS a

    WHERE NOT EXISTS (

        SELECT 1

        FROM
            `{project_id}.staging.stg_aldeia_geografia` AS ag

        WHERE ag.aldeia_id = a.aldeia_id
            AND ag.mapping_status = 'RESOLVED'

    )

    UNION ALL

    -- DQ_38: Geographic entities without associations

    SELECT
        'DQ_38',
        'Geographic entities without associations',
        COUNT(*)

    FROM
        `{project_id}.staging.stg_geografia` AS g

    WHERE NOT EXISTS (

        SELECT 1

        FROM
            `{project_id}.staging.stg_aldeia_geografia` AS ag

        WHERE ag.freguesia = g.freguesia
            AND ag.concelho = g.concelho
            AND ag.distrito = g.distrito
            AND ag.mapping_status = 'RESOLVED'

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