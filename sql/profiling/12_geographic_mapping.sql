-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Profiling
-- Description: Resolve parish-municipality mappings
-- ==================================================

WITH source_data AS (

    SELECT
        aldeia_id,
        nome_aldeia,
        freguesia_original,
        concelho_original,
        distrito,
        nuts_iii,
        nuts_ii,

        ARRAY_LENGTH(
            SPLIT(concelho_original, ';')
        ) AS total_concelhos

    FROM
        `{project_id}.staging.stg_aldeias_clean`

),

-- Expand parish associations

expanded_parishes AS (

    SELECT
        aldeia_id,
        nome_aldeia,
        TRIM(freguesia) AS freguesia,
        concelho_original,
        distrito,
        nuts_iii,
        nuts_ii,
        total_concelhos

    FROM source_data

    CROSS JOIN UNNEST(
        SPLIT(freguesia_original, ';')
    ) AS freguesia

),

-- Extract unambiguous geographic mappings

reference_mapping AS (

    SELECT DISTINCT
        freguesia,
        concelho_original AS concelho,
        distrito

    FROM expanded_parishes

    WHERE total_concelhos = 1

),

-- Resolve geographic associations

resolved_geography AS (

    SELECT
        p.aldeia_id,
        p.nome_aldeia,
        p.freguesia,
        p.concelho_original,

        CASE
            WHEN p.total_concelhos = 1
                THEN p.concelho_original
            ELSE r.concelho
        END AS concelho_normalizado,

        p.distrito,
        p.nuts_iii,
        p.nuts_ii

    FROM expanded_parishes AS p

    LEFT JOIN reference_mapping AS r
        ON p.freguesia = r.freguesia
        AND p.distrito = r.distrito
        AND p.total_concelhos > 1
        AND r.concelho IN UNNEST(
            ARRAY(
                SELECT TRIM(c)
                FROM UNNEST(
                    SPLIT(p.concelho_original, ';')
                ) AS c
            )
        )

)

SELECT
    *,

    CASE
        WHEN concelho_normalizado IS NULL
            THEN 'UNRESOLVED'
        ELSE 'RESOLVED'
    END AS mapping_status

FROM resolved_geography

ORDER BY
    aldeia_id,
    freguesia;