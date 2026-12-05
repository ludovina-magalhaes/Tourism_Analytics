-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Text Quality
-- ==================================================

WITH unpivoted_data AS (

    SELECT
        attribute,
        value

    FROM `{project_id}.raw.aldeias_montanha`

    UNPIVOT INCLUDE NULLS (
        value FOR attribute IN (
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
        value != TRIM(value)
    ) AS leading_trailing_spaces,

    COUNTIF(
        REGEXP_CONTAINS(value, r' {2,}')
    ) AS multiple_spaces,

    COUNTIF(
        REGEXP_CONTAINS(value, r'[\t\r\n]')
    ) AS tabs_line_breaks,

    COUNTIF(
        REGEXP_CONTAINS(value, r'<[^>]+>')
    ) AS html_tags,

    COUNTIF(
        REGEXP_CONTAINS(value, r'[\x00-\x1F\x7F]')
    ) AS control_characters,

    COUNTIF(
        value != TRIM(value)
        OR REGEXP_CONTAINS(value, r' {2,}')
        OR REGEXP_CONTAINS(value, r'<[^>]+>')
        OR REGEXP_CONTAINS(value, r'[\x00-\x1F\x7F]')
    ) AS affected_records

FROM unpivoted_data

GROUP BY attribute

ORDER BY affected_records DESC, attribute;