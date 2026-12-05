CREATE OR REPLACE TABLE
    `{project_id}.core.concelhos`
(
    concelho_id STRING NOT NULL
        OPTIONS(description = 'Deterministic surrogate key'),

    distrito_id STRING NOT NULL
        OPTIONS(description = 'Reference to administrative district'),

    nuts_iii_id STRING NOT NULL
        OPTIONS(description = 'Reference to NUTS III region'),

    nome_concelho STRING NOT NULL
        OPTIONS(description = 'Municipality name'),

    PRIMARY KEY (concelho_id) NOT ENFORCED,

    FOREIGN KEY (distrito_id)
        REFERENCES `{project_id}.core.distritos` (distrito_id)
        NOT ENFORCED,

    FOREIGN KEY (nuts_iii_id)
        REFERENCES `{project_id}.core.nuts_iii` (nuts_iii_id)
        NOT ENFORCED
)
OPTIONS (
    description = 'Normalized Portuguese municipalities'
)
AS

WITH source_data AS (

    SELECT DISTINCT
        concelho AS nome_concelho,
        distrito AS nome_distrito,
        nuts_iii AS nome_nuts_iii

    FROM `{project_id}.staging.stg_geografia`

),

final AS (

    SELECT
        TO_HEX(
            SHA256(
                TO_JSON_STRING(
                    STRUCT(
                        s.nome_concelho AS concelho,
                        s.nome_distrito AS distrito
                    )
                )
            )
        ) AS concelho_id,

        d.distrito_id,
        n.nuts_iii_id,
        s.nome_concelho

    FROM source_data AS s

    LEFT JOIN `{project_id}.core.distritos` AS d
        ON s.nome_distrito = d.nome_distrito

    LEFT JOIN `{project_id}.core.nuts_iii` AS n
        ON s.nome_nuts_iii = n.nome_nuts_iii

)

SELECT *
FROM final;