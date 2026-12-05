CREATE OR REPLACE TABLE
    `{project_id}.core.distritos`
(
    distrito_id STRING NOT NULL
        OPTIONS(description = 'Deterministic surrogate key'),

    nome_distrito STRING NOT NULL
        OPTIONS(description = 'District name'),

    PRIMARY KEY (distrito_id) NOT ENFORCED
)
OPTIONS (
    description = 'Normalized Portuguese administrative districts'
)
AS

WITH source_data AS (

    SELECT DISTINCT
        distrito AS nome_distrito

    FROM `{project_id}.staging.stg_geografia`

),

final AS (

    SELECT
        TO_HEX(SHA256(nome_distrito)) AS distrito_id,
        nome_distrito

    FROM source_data

)

SELECT *
FROM final;