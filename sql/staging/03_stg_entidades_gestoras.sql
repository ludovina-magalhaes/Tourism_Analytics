-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: STAGING
-- Model: stg_entidades_gestoras
-- Description: Management entities
-- Grain: One row per management entity
-- Natural key candidate: nome_entidade
-- ==================================================

CREATE OR REPLACE TABLE
    `{project_id}.staging.stg_entidades_gestoras`

OPTIONS (
    description = 'Mountain villages management entities'
)

AS

SELECT DISTINCT
    nome_entidade,
    email,
    website_url,
    endereco_entidade,
    codigo_postal,
    localidade_postal

FROM
    `{project_id}.staging.stg_aldeias_clean`;