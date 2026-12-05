CREATE OR REPLACE TABLE
    `{project_id}.core.nuts_iii`
(
    nuts_iii_id STRING NOT NULL
        OPTIONS(description = 'Deterministic surrogate key'),

    nuts_ii_id STRING NOT NULL
        OPTIONS(description = 'Reference to NUTS II region'),

    nome_nuts_iii STRING NOT NULL
        OPTIONS(description = 'NUTS III region name'),

    PRIMARY KEY (nuts_iii_id) NOT ENFORCED,

    FOREIGN KEY (nuts_ii_id)
        REFERENCES `{project_id}.core.nuts_ii` (nuts_ii_id)
        NOT ENFORCED
)
OPTIONS (
    description = 'Normalized NUTS III geographic regions'
)
AS

WITH source_data AS (

    SELECT DISTINCT
        nuts_iii AS nome_nuts_iii,
        nuts_ii AS nome_nuts_ii

    FROM `{project_id}.staging.stg_geografia`

),

final AS (

    SELECT
        TO_HEX(SHA256(s.nome_nuts_iii)) AS nuts_iii_id,
        n.nuts_ii_id,
        s.nome_nuts_iii

    FROM source_data AS s

    LEFT JOIN `{project_id}.core.nuts_ii` AS n
        ON s.nome_nuts_ii = n.nome_nuts_ii

)

SELECT *
FROM final;