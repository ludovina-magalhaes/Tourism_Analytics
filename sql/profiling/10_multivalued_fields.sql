-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Multivalued Fields
-- ==================================================

WITH source_data AS (

    SELECT
        SAFE_CAST(OBJECTID AS INT64) AS aldeia_id,
        TRIM(Denominacao) AS nome_aldeia,
        TRIM(Freguesia) AS freguesia_original,
        TRIM(Concelho) AS concelho_original,
        TRIM(Distrito) AS distrito

    FROM `{project_id}.raw.aldeias_montanha`

),

multivalued_analysis AS (

    SELECT
        aldeia_id,
        nome_aldeia,
        freguesia_original,
        concelho_original,
        distrito,

        SPLIT(freguesia_original, ';')
            AS freguesia_array,

        SPLIT(concelho_original, ';')
            AS concelho_array

    FROM source_data

),

classified AS (

    SELECT
        aldeia_id,
        nome_aldeia,
        freguesia_original,
        concelho_original,
        distrito,

        ARRAY_LENGTH(freguesia_array)
            AS total_freguesias,

        ARRAY_LENGTH(concelho_array)
            AS total_concelhos

    FROM multivalued_analysis

)

SELECT
    aldeia_id,
    nome_aldeia,
    freguesia_original,
    concelho_original,
    distrito,
    total_freguesias,
    total_concelhos,

    CASE
        WHEN total_freguesias > 1
            AND total_concelhos > 1
            THEN 'MULTIPLE_PARISHES_AND_MUNICIPALITIES'

        WHEN total_freguesias > 1
            THEN 'MULTIPLE_PARISHES'

        WHEN total_concelhos > 1
            THEN 'MULTIPLE_MUNICIPALITIES'

        ELSE 'SINGLE_GEOGRAPHY'

    END AS geography_type

FROM classified

WHERE total_freguesias > 1
    OR total_concelhos > 1

ORDER BY
    total_concelhos DESC,
    total_freguesias DESC,
    aldeia_id;