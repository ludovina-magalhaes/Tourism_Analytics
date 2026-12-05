-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: STAGING
-- Model: stg_geografia
-- Description: Distinct geographic entities
-- Grain: One row per geographic entity
-- Natural key candidate: freguesia, concelho, distrito
-- ==================================================

CREATE OR REPLACE TABLE
    `{project_id}.staging.stg_geografia`

OPTIONS (
    description = 'Distinct normalized geographic entities'
)

AS

SELECT DISTINCT
    freguesia,
    concelho,
    distrito,
    nuts_iii,
    nuts_ii

FROM
    `{project_id}.staging.stg_aldeia_geografia`

WHERE
    mapping_status = 'RESOLVED';