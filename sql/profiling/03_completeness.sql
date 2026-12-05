-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Data Completeness
-- ==================================================

WITH unpivoted_data AS (

    SELECT
        attribute,
        value

    FROM `{project_id}.raw.aldeias_montanha`

    UNPIVOT INCLUDE NULLS (
        value FOR attribute IN (
            X,
            Y,
            OBJECTID,
            Denominacao,
            EntidadeGestora,
            E_mail,
            Link,
            Endereco_ent_gest,
            Codigo_postal,
            Localidade_CP,
            FiabilidadeGeo,
            Freguesia,
            Concelho,
            RedeAldeias,
            Distrito,
            NUTSIII,
            NUTSII,
            ERT
        )
    )
)

SELECT
    attribute,

    COUNT(*) AS total_records,

    COUNTIF(
        value IS NULL
    ) AS null_values,

    COUNTIF(
        TRIM(value) = ''
    ) AS empty_values,

    COUNTIF(
        UPPER(TRIM(value)) IN ('-', 'N/A', 'NA', 'NULL')
    ) AS missing_markers,

    COUNTIF(
        value IS NULL
        OR TRIM(value) = ''
        OR UPPER(TRIM(value)) IN ('-', 'N/A', 'NA', 'NULL')
    ) AS total_missing,

    ROUND(
        100 * SAFE_DIVIDE(
            COUNTIF(
                value IS NOT NULL
                AND TRIM(value) != ''
                AND UPPER(TRIM(value)) NOT IN (
                    '-', 'N/A', 'NA', 'NULL'
                )
            ),
            COUNT(*)
        ),
        2
    ) AS completeness_pct

FROM unpivoted_data

GROUP BY attribute

ORDER BY completeness_pct ASC, attribute;