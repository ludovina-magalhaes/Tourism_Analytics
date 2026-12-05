-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Format Validation
-- ==================================================

WITH source_data AS (

    SELECT
        Codigo_postal,
        E_mail,
        Link,

        REGEXP_EXTRACT(
            Link,
            r'(?i)href\s*=\s*["\x27]([^"\x27]+)["\x27]'
        ) AS extracted_url

    FROM `{project_id}.raw.aldeias_montanha`

),

attributes AS (

    SELECT
        'Codigo_postal' AS attribute,
        Codigo_postal AS original_value,
        Codigo_postal AS value_to_validate,
        r'^[0-9]{4}-[0-9]{3}$' AS expected_pattern

    FROM source_data

    UNION ALL

    SELECT
        'E_mail',
        E_mail,
        E_mail,
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$'

    FROM source_data

    UNION ALL

    SELECT
        'Link',
        Link,
        COALESCE(extracted_url, Link),
        r'(?i)^https?://[^/\s<>"]+[^\s<>"]*$'

    FROM source_data

),

classified AS (

    SELECT
        attribute,

        CASE
            WHEN original_value IS NULL
                OR TRIM(original_value) = ''
                OR UPPER(TRIM(original_value))
                    IN ('-', 'N/A', 'NA', 'NULL')
                THEN 'MISSING'

            WHEN REGEXP_CONTAINS(
                TRIM(value_to_validate),
                expected_pattern
            )
                THEN 'VALID'

            ELSE 'INVALID'

        END AS format_status

    FROM attributes

)

SELECT
    attribute,

    COUNT(*) AS total_records,

    COUNTIF(
        format_status = 'VALID'
    ) AS valid_format,

    COUNTIF(
        format_status = 'INVALID'
    ) AS invalid_format,

    COUNTIF(
        format_status = 'MISSING'
    ) AS missing_values,

    ROUND(
        100 * SAFE_DIVIDE(
            COUNTIF(format_status = 'VALID'),
            COUNTIF(format_status != 'MISSING')
        ),
        2
    ) AS validity_pct

FROM classified

GROUP BY attribute

ORDER BY attribute;