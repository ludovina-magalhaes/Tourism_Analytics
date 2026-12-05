CREATE OR REPLACE TABLE
    `{project_id}.core.nuts_ii`
(
    nuts_ii_id STRING NOT NULL
        OPTIONS(description = 'Deterministic surrogate key'),

    nome_nuts_ii STRING NOT NULL
        OPTIONS(description = 'NUTS II region name'),

    PRIMARY KEY (nuts_ii_id) NOT ENFORCED
)
OPTIONS (
    description = 'Normalized NUTS II geographic regions'
)
AS

WITH source_data AS (

    SELECT DISTINCT
        nuts_ii AS nome_nuts_ii

    FROM `{project_id}.staging.stg_geografia`

),

final AS (

    SELECT
        TO_HEX(SHA256(nome_nuts_ii)) AS nuts_ii_id,
        nome_nuts_ii

    FROM source_data

)

SELECT *
FROM final;