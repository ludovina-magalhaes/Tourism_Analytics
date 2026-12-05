-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Duplicate Detection
-- ==================================================

WITH source_data AS (

    SELECT *
    FROM `{project_id}.raw.aldeias_montanha`

),

exact_duplicates AS (

    SELECT
        TO_JSON_STRING(t) AS row_content,
        COUNT(*) AS occurrences

    FROM source_data AS t

    GROUP BY row_content

    HAVING COUNT(*) > 1

),

duplicate_ids AS (

    SELECT
        SAFE_CAST(OBJECTID AS INT64) AS aldeia_id,
        COUNT(*) AS occurrences

    FROM source_data

    WHERE SAFE_CAST(OBJECTID AS INT64) IS NOT NULL

    GROUP BY aldeia_id

    HAVING COUNT(*) > 1

),

duplicate_names AS (

    SELECT
        LOWER(
            REGEXP_REPLACE(
                TRIM(Denominacao),
                r'\s+',
                ' '
            )
        ) AS normalized_name,

        COUNT(*) AS occurrences

    FROM source_data

    WHERE Denominacao IS NOT NULL

    GROUP BY normalized_name

    HAVING COUNT(*) > 1

)

SELECT
    'EXACT_DUPLICATES' AS check_name,
    COUNT(*) AS duplicate_groups,
    COALESCE(SUM(occurrences), 0) AS affected_records,
    COALESCE(SUM(occurrences - 1), 0) AS excess_records

FROM exact_duplicates

UNION ALL

SELECT
    'DUPLICATE_IDS',
    COUNT(*),
    COALESCE(SUM(occurrences), 0),
    COALESCE(SUM(occurrences - 1), 0)

FROM duplicate_ids

UNION ALL

SELECT
    'DUPLICATE_NAMES',
    COUNT(*),
    COALESCE(SUM(occurrences), 0),
    COALESCE(SUM(occurrences - 1), 0)

FROM duplicate_names;