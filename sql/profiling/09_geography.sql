-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Geographic Hierarchies
-- ==================================================

WITH source_data AS (

    SELECT
        TRIM(Freguesia) AS freguesia,
        TRIM(Concelho) AS concelho,
        TRIM(Distrito) AS distrito,
        TRIM(NUTSIII) AS nuts_iii,
        TRIM(NUTSII) AS nuts_ii

    FROM `{project_id}.raw.aldeias_montanha`

),

relationships AS (

    SELECT
        'FREGUESIA -> CONCELHO' AS relationship,
        freguesia AS child_value,
        concelho AS parent_value

    FROM source_data

    UNION ALL

    SELECT
        'CONCELHO -> DISTRITO',
        concelho,
        distrito

    FROM source_data

    UNION ALL

    SELECT
        'CONCELHO -> NUTS III',
        concelho,
        nuts_iii

    FROM source_data

    UNION ALL

    SELECT
        'NUTS III -> NUTS II',
        nuts_iii,
        nuts_ii

    FROM source_data

),

relationship_profile AS (

    SELECT
        relationship,
        child_value,

        COUNT(DISTINCT parent_value)
            AS distinct_parents,

        STRING_AGG(
            DISTINCT parent_value,
            ' | '
            ORDER BY parent_value
        ) AS parent_values,

        COUNT(*) AS total_records

    FROM relationships

    GROUP BY
        relationship,
        child_value

)

SELECT
    relationship,
    child_value,
    distinct_parents,
    parent_values,
    total_records,

    CASE
        WHEN distinct_parents = 1
            THEN 'CONSISTENT'

        WHEN distinct_parents = 0
            THEN 'MISSING_PARENT'

        ELSE 'REQUIRES_REVIEW'

    END AS relationship_status

FROM relationship_profile

ORDER BY
    relationship,
    distinct_parents DESC,
    child_value;