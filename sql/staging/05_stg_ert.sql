-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: STAGING
-- Model: stg_ert
-- Description: Regional tourism entities
-- Grain: One row per regional tourism entity
-- Natural key candidate: nome_ert
-- ==================================================

CREATE OR REPLACE TABLE
    `{project_id}.staging.stg_ert`

OPTIONS (
    description = 'Distinct regional tourism entities'
)

AS

SELECT DISTINCT
    nome_ert

FROM
    `{project_id}.staging.stg_aldeias_clean`;