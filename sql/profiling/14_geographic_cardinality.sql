-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Profiling
-- Description: Normalized geographic cardinality
-- ==================================================

WITH source_data AS (

    SELECT *
    FROM
        `{project_id}.staging.stg_aldeia_geografia`

),

distinct_geographies AS (

    SELECT DISTINCT
        freguesia,
        concelho,
        distrito

    FROM source_data

)

SELECT
    COUNT(*) AS total_associations,
    COUNT(DISTINCT aldeia_id) AS total_aldeias,
    COUNT(DISTINCT freguesia) AS total_freguesias,

    (
        SELECT COUNT(*)
        FROM distinct_geographies
    ) AS total_geografias,

    COUNT(DISTINCT concelho) AS total_concelhos,
    COUNT(DISTINCT distrito) AS total_distritos,
    COUNT(DISTINCT nuts_iii) AS total_nuts_iii,
    COUNT(DISTINCT nuts_ii) AS total_nuts_ii

FROM source_data;