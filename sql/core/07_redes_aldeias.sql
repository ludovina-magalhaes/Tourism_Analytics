CREATE OR REPLACE TABLE
    `{project_id}.core.redes_aldeias`
(
    rede_id STRING NOT NULL
        OPTIONS(description = 'Deterministic surrogate key'),

    nome_rede STRING NOT NULL
        OPTIONS(description = 'Tourism network name'),

    PRIMARY KEY (rede_id) NOT ENFORCED
)
OPTIONS (
    description = 'Normalized mountain village tourism networks'
)
AS

WITH source_data AS (

    SELECT
        nome_rede

    FROM `{project_id}.staging.stg_redes_aldeias`

),

final AS (

    SELECT
        TO_HEX(SHA256(nome_rede)) AS rede_id,
        nome_rede

    FROM source_data

)

SELECT *
FROM final;