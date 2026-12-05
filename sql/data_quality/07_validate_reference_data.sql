-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Quality
-- Description: Reference data and source reconciliation
-- ==================================================

WITH reference_data AS (

    SELECT
        TRIM(freguesia) AS freguesia,
        TRIM(concelho) AS concelho,
        TRIM(distrito) AS distrito,
        TRIM(source_url) AS source_url

    FROM `{project_id}.raw.geographic_mapping`

),

geographic_mapping AS (

    SELECT *
    FROM `{project_id}.staging.stg_aldeia_geografia`

),

source_data AS (

    SELECT *
    FROM `{project_id}.staging.stg_aldeias_clean`

),

expected_associations AS (

    SELECT DISTINCT
        aldeia_id,
        TRIM(freguesia) AS freguesia

    FROM source_data

    CROSS JOIN UNNEST(
        SPLIT(freguesia_original, ';')
    ) AS freguesia

),

quality_tests AS (

    -- DQ_57: Missing required reference attributes

    SELECT
        'DQ_57' AS test_id,
        'Null reference attributes' AS test_name,
        COUNT(*) AS failed_records

    FROM reference_data

    WHERE
        freguesia IS NULL
        OR concelho IS NULL
        OR distrito IS NULL
        OR source_url IS NULL

    UNION ALL

    -- DQ_58: Empty reference attributes

    SELECT
        'DQ_58',
        'Empty reference attributes',
        COUNT(*)

    FROM reference_data

    WHERE
        freguesia = ''
        OR concelho = ''
        OR distrito = ''
        OR source_url = ''

    UNION ALL

    -- DQ_59: Duplicate reference keys

    SELECT
        'DQ_59',
        'Duplicate geographic reference keys',
        COALESCE(SUM(total_records - 1), 0)

    FROM (

        SELECT
            freguesia,
            concelho,
            distrito,
            COUNT(*) AS total_records

        FROM reference_data

        GROUP BY
            freguesia,
            concelho,
            distrito

        HAVING COUNT(*) > 1

    )

    UNION ALL

    -- DQ_60: Conflicting municipality references

    SELECT
        'DQ_60',
        'Conflicting geographic references',
        COUNT(*)

    FROM (

        SELECT
            freguesia,
            distrito

        FROM reference_data

        GROUP BY
            freguesia,
            distrito

        HAVING COUNT(DISTINCT concelho) > 1

    )

    UNION ALL

    -- DQ_61: Invalid reference URLs

    SELECT
        'DQ_61',
        'Invalid reference source URLs',
        COUNT(*)

    FROM reference_data

    WHERE
        source_url IS NULL
        OR NOT REGEXP_CONTAINS(
            source_url,
            r'(?i)^https?://[^/\s<>"]+[^\s<>"]*$'
        )

    UNION ALL

    -- DQ_62: Unused external references

    SELECT
        'DQ_62',
        'Unused external geographic references',
        COUNT(*)

    FROM reference_data AS r

    WHERE NOT EXISTS (

        SELECT 1

        FROM geographic_mapping AS g

        WHERE
            g.freguesia = r.freguesia
            AND g.concelho = r.concelho
            AND g.distrito = r.distrito
            AND TRIM(g.source_url) = r.source_url
            AND g.mapping_method = 'EXTERNAL_REFERENCE'
            AND g.mapping_status = 'RESOLVED'

    )

    UNION ALL

    -- DQ_63: Missing original village-parish associations

    SELECT
        'DQ_63',
        'Missing original village parish associations',
        COUNT(*)

    FROM expected_associations AS e

    WHERE NOT EXISTS (

        SELECT 1

        FROM geographic_mapping AS g

        WHERE
            g.aldeia_id = e.aldeia_id
            AND g.freguesia = e.freguesia
            AND g.mapping_status = 'RESOLVED'

    )

    UNION ALL

    -- DQ_64: Geographic attributes changed during mapping

    SELECT
        'DQ_64',
        'Geographic attributes inconsistent with source',
        COUNT(*)

    FROM geographic_mapping AS g

    INNER JOIN source_data AS s
        ON g.aldeia_id = s.aldeia_id

    WHERE
        g.distrito IS DISTINCT FROM s.distrito
        OR g.nuts_iii IS DISTINCT FROM s.nuts_iii
        OR g.nuts_ii IS DISTINCT FROM s.nuts_ii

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