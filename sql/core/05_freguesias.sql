CREATE OR REPLACE TABLE
    `{project_id}.core.freguesias`
(
    freguesia_id STRING NOT NULL
        OPTIONS(description = 'Deterministic surrogate key'),

    concelho_id STRING NOT NULL
        OPTIONS(description = 'Reference to municipality'),

    nome_freguesia STRING NOT NULL
        OPTIONS(description = 'Civil parish name'),

    PRIMARY KEY (freguesia_id) NOT ENFORCED,

    FOREIGN KEY (concelho_id)
        REFERENCES `{project_id}.core.concelhos` (concelho_id)
        NOT ENFORCED
)
OPTIONS (
    description = 'Normalized Portuguese civil parishes'
)
AS

WITH source_data AS (

    SELECT DISTINCT
        freguesia AS nome_freguesia,
        concelho AS nome_concelho,
        distrito AS nome_distrito

    FROM `{project_id}.staging.stg_geografia`

),

final AS (

    SELECT
        TO_HEX(
            SHA256(
                TO_JSON_STRING(
                    STRUCT(
                        s.nome_freguesia AS freguesia,
                        s.nome_concelho AS concelho,
                        s.nome_distrito AS distrito
                    )
                )
            )
        ) AS freguesia_id,

        c.concelho_id,
        s.nome_freguesia

    FROM source_data AS s

    LEFT JOIN `{project_id}.core.distritos` AS d
        ON s.nome_distrito = d.nome_distrito

    LEFT JOIN `{project_id}.core.concelhos` AS c
        ON s.nome_concelho = c.nome_concelho
        AND d.distrito_id = c.distrito_id

)

SELECT *
FROM final;