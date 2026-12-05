-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Quality
-- Description: Geographic mapping quality validation
-- ==================================================

WITH source_data AS (

    SELECT *
    FROM `{project_id}.staging.stg_aldeias_clean`

),

geographic_mapping AS (

    SELECT *
    FROM `{project_id}.staging.stg_aldeia_geografia`

),

external_reference AS (

    SELECT *
    FROM `{project_id}.raw.geographic_mapping`

),

internal_reference AS (

    SELECT DISTINCT
        TRIM(freguesia) AS freguesia,
        TRIM(concelho_original) AS concelho,
        distrito

    FROM source_data

    CROSS JOIN UNNEST(
        SPLIT(freguesia_original, ';')
    ) AS freguesia

    WHERE
        ARRAY_LENGTH(
            SPLIT(concelho_original, ';')
        ) = 1

),

quality_tests AS (

    -- DQ_49: Unresolved geographic associations

    SELECT
        'DQ_49' AS test_id,
        'Unresolved geographic associations' AS test_name,
        COUNT(*) AS failed_records

    FROM geographic_mapping

    WHERE
        mapping_status IS NULL
        OR mapping_status != 'RESOLVED'

    UNION ALL

    -- DQ_50: Invalid mapping methods

    SELECT
        'DQ_50',
        'Invalid geographic mapping methods',
        COUNT(*)

    FROM geographic_mapping

    WHERE
        mapping_method IS NULL
        OR mapping_method NOT IN (
            'DIRECT',
            'INTERNAL_REFERENCE',
            'EXTERNAL_REFERENCE'
        )

    UNION ALL

    -- DQ_51: External mapping without provenance

    SELECT
        'DQ_51',
        'External mappings without source URL',
        COUNT(*)

    FROM geographic_mapping

    WHERE
        mapping_method = 'EXTERNAL_REFERENCE'
        AND (
            source_url IS NULL
            OR TRIM(source_url) = ''
        )

    UNION ALL

    -- DQ_52: Municipality not present in source

    SELECT
        'DQ_52',
        'Municipalities inconsistent with source',
        COUNT(*)

    FROM geographic_mapping AS g

    INNER JOIN source_data AS s
        ON g.aldeia_id = s.aldeia_id

    WHERE
        g.concelho IS NULL
        OR g.concelho NOT IN UNNEST(
            ARRAY(
                SELECT TRIM(c)
                FROM UNNEST(
                    SPLIT(s.concelho_original, ';')
                ) AS c
            )
        )

    UNION ALL

    -- DQ_53: Parish not present in source

    SELECT
        'DQ_53',
        'Parishes inconsistent with source',
        COUNT(*)

    FROM geographic_mapping AS g

    INNER JOIN source_data AS s
        ON g.aldeia_id = s.aldeia_id

    WHERE
        g.freguesia IS NULL
        OR g.freguesia NOT IN UNNEST(
            ARRAY(
                SELECT TRIM(f)
                FROM UNNEST(
                    SPLIT(s.freguesia_original, ';')
                ) AS f
            )
        )

    UNION ALL

    -- DQ_54: Invalid direct mapping

    SELECT
        'DQ_54',
        'Invalid direct geographic mappings',
        COUNT(*)

    FROM geographic_mapping AS g

    INNER JOIN source_data AS s
        ON g.aldeia_id = s.aldeia_id

    WHERE
        g.mapping_method = 'DIRECT'
        AND (
            ARRAY_LENGTH(
                SPLIT(s.concelho_original, ';')
            ) != 1
            OR g.concelho IS DISTINCT FROM
                TRIM(s.concelho_original)
        )

    UNION ALL

    -- DQ_55: Internal mapping without evidence

    SELECT
        'DQ_55',
        'Internal mappings without reference evidence',
        COUNT(*)

    FROM geographic_mapping AS g

    WHERE
        g.mapping_method = 'INTERNAL_REFERENCE'
        AND NOT EXISTS (

            SELECT 1

            FROM internal_reference AS r

            WHERE
                g.freguesia = r.freguesia
                AND g.concelho = r.concelho
                AND g.distrito = r.distrito

        )

    UNION ALL

    -- DQ_56: External mapping without evidence

    SELECT
        'DQ_56',
        'External mappings without reference evidence',
        COUNT(*)

    FROM geographic_mapping AS g

    WHERE
        g.mapping_method = 'EXTERNAL_REFERENCE'
        AND NOT EXISTS (

            SELECT 1

            FROM external_reference AS r

            WHERE
                g.freguesia = TRIM(r.freguesia)
                AND g.concelho = TRIM(r.concelho)
                AND g.distrito = TRIM(r.distrito)
                AND g.source_url = r.source_url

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