-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: STAGING
-- Model: stg_redes_aldeias
-- Description: Mountain village tourism networks
-- Grain: One row per tourism network
-- Natural key candidate: nome_rede
-- ==================================================

CREATE OR REPLACE TABLE
    `{project_id}.staging.stg_redes_aldeias`

OPTIONS (
    description = 'Distinct mountain village tourism networks'
)

AS

SELECT DISTINCT
    nome_rede

FROM
    `{project_id}.staging.stg_aldeias_clean`;