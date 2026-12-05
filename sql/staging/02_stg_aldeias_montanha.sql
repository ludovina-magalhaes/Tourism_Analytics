-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: STAGING
-- Model: stg_aldeias_montanha
-- Description: Mountain villages entity
-- Grain: One row per village
-- Natural key: aldeia_id
-- ==================================================

CREATE OR REPLACE TABLE
    `{project_id}.staging.stg_aldeias_montanha`

OPTIONS (
    description = 'Mountain villages and spatial attributes'
)

AS

SELECT
    aldeia_id,
    nome_aldeia,
    coordinate_x,
    coordinate_y,
    fiabilidade_geo

FROM
    `{project_id}.staging.stg_aldeias_clean`;