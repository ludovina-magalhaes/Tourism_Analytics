CREATE OR REPLACE TABLE
    `{project_id}.core.entidades_gestoras`
(
    entidade_id STRING NOT NULL
        OPTIONS(description = 'Deterministic surrogate key'),

    nome_entidade STRING NOT NULL
        OPTIONS(description = 'Management entity name'),

    email STRING
        OPTIONS(description = 'Management entity email address'),

    website_url STRING
        OPTIONS(description = 'Management entity website URL'),

    endereco_entidade STRING
        OPTIONS(description = 'Management entity address'),

    codigo_postal STRING
        OPTIONS(description = 'Postal code'),

    localidade_postal STRING
        OPTIONS(description = 'Postal locality'),

    PRIMARY KEY (entidade_id) NOT ENFORCED
)
OPTIONS (
    description = 'Normalized tourism management entities'
)
AS

WITH source_data AS (

    SELECT
        nome_entidade,
        email,
        website_url,
        endereco_entidade,
        codigo_postal,
        localidade_postal

    FROM `{project_id}.staging.stg_entidades_gestoras`

),

final AS (

    SELECT
        TO_HEX(SHA256(nome_entidade)) AS entidade_id,
        nome_entidade,
        email,
        website_url,
        endereco_entidade,
        codigo_postal,
        localidade_postal

    FROM source_data

)

SELECT *
FROM final;