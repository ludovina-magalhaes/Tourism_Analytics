CREATE OR REPLACE TABLE
    `{project_id}.core.ert`
(
    ert_id STRING NOT NULL
        OPTIONS(description = 'Deterministic surrogate key'),

    nome_ert STRING NOT NULL
        OPTIONS(description = 'Regional tourism entity name'),

    PRIMARY KEY (ert_id) NOT ENFORCED
)
OPTIONS (
    description = 'Normalized regional tourism entities'
)
AS

WITH source_data AS (

    SELECT
        nome_ert

    FROM `{project_id}.staging.stg_ert`

),

final AS (

    SELECT
        TO_HEX(SHA256(nome_ert)) AS ert_id,
        nome_ert

    FROM source_data

)

SELECT *
FROM final;