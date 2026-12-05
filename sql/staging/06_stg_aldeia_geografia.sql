-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: STAGING
-- Model: stg_aldeia_geografia
-- Description: Village geographic associations
-- Grain: One row per village-parish association
-- ==================================================

CREATE OR REPLACE TABLE
    `{project_id}.staging.stg_aldeia_geografia`

OPTIONS (
    description = 'Normalized village geographic associations'
)

AS

WITH source_data AS (

    SELECT
        aldeia_id,
        freguesia_original,
        concelho_original,
        distrito,
        nuts_iii,
        nuts_ii,

        ARRAY(
            SELECT DISTINCT TRIM(c)
            FROM UNNEST(
                SPLIT(concelho_original, ';')
            ) AS c
        ) AS concelhos

    FROM
        `{project_id}.staging.stg_aldeias_clean`

),

-- Expand parish associations

expanded_parishes AS (

    SELECT
        aldeia_id,
        TRIM(freguesia) AS freguesia,
        concelhos,
        distrito,
        nuts_iii,
        nuts_ii

    FROM source_data

    CROSS JOIN UNNEST(
        SPLIT(freguesia_original, ';')
    ) AS freguesia

),

-- Internal geographic reference

internal_reference AS (

    SELECT DISTINCT
        freguesia,
        concelhos[SAFE_OFFSET(0)] AS concelho,
        distrito

    FROM expanded_parishes

    WHERE ARRAY_LENGTH(concelhos) = 1

),

-- External geographic reference

external_reference AS (

    SELECT DISTINCT
        TRIM(freguesia) AS freguesia,
        TRIM(concelho) AS concelho,
        TRIM(distrito) AS distrito,
        source_url

    FROM
        `{project_id}.raw.geographic_mapping`

),

-- Identify possible municipality matches

mapping_candidates AS (

    SELECT
        p.*,

        ARRAY(

            SELECT DISTINCT i.concelho

            FROM internal_reference AS i

            WHERE i.freguesia = p.freguesia
                AND i.distrito = p.distrito
                AND i.concelho IN UNNEST(p.concelhos)

        ) AS internal_matches,

        ARRAY(

            SELECT DISTINCT e.concelho

            FROM external_reference AS e

            WHERE e.freguesia = p.freguesia
                AND e.distrito = p.distrito
                AND e.concelho IN UNNEST(p.concelhos)

        ) AS external_matches

    FROM expanded_parishes AS p

),

-- Consolidate municipality candidates

combined_candidates AS (

    SELECT
        *,

        ARRAY(

            SELECT DISTINCT c

            FROM UNNEST(
                ARRAY_CONCAT(
                    internal_matches,
                    external_matches
                )
            ) AS c

        ) AS valid_matches

    FROM mapping_candidates

),

-- Resolve municipality and mapping method

resolved_geography AS (

    SELECT
        aldeia_id,
        freguesia,

        CASE
            WHEN ARRAY_LENGTH(concelhos) = 1
                THEN concelhos[SAFE_OFFSET(0)]

            WHEN ARRAY_LENGTH(valid_matches) = 1
                THEN valid_matches[SAFE_OFFSET(0)]

            ELSE NULL

        END AS concelho,

        distrito,
        nuts_iii,
        nuts_ii,

        CASE
            WHEN ARRAY_LENGTH(concelhos) = 1
                THEN 'DIRECT'

            WHEN ARRAY_LENGTH(valid_matches) > 1
                THEN 'AMBIGUOUS'

            WHEN ARRAY_LENGTH(valid_matches) = 0
                THEN 'UNRESOLVED'

            WHEN ARRAY_LENGTH(internal_matches) = 1
                THEN 'INTERNAL_REFERENCE'

            WHEN ARRAY_LENGTH(external_matches) = 1
                THEN 'EXTERNAL_REFERENCE'

            ELSE 'UNRESOLVED'

        END AS mapping_method

    FROM combined_candidates

)

SELECT
    r.*,

    CASE
        WHEN mapping_method = 'AMBIGUOUS'
            THEN 'AMBIGUOUS'

        WHEN concelho IS NULL
            THEN 'UNRESOLVED'

        ELSE 'RESOLVED'

    END AS mapping_status,

    CASE
        WHEN mapping_method = 'EXTERNAL_REFERENCE'
            THEN (

                SELECT MIN(e.source_url)

                FROM external_reference AS e

                WHERE e.freguesia = r.freguesia
                    AND e.concelho = r.concelho
                    AND e.distrito = r.distrito

            )

        ELSE NULL

    END AS source_url

FROM resolved_geography AS r;