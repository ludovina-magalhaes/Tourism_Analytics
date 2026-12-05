CREATE OR REPLACE TABLE
    `{project_id}.core.aldeia_geografia`
(
    aldeia_id INT64 NOT NULL
        OPTIONS(description = 'Reference to mountain village'),

    freguesia_id STRING NOT NULL
        OPTIONS(description = 'Reference to civil parish'),

    mapping_method STRING NOT NULL
        OPTIONS(description = 'Geographic association resolution method'),

    source_url STRING
        OPTIONS(description = 'External geographic reference source'),

    PRIMARY KEY (aldeia_id, freguesia_id) NOT ENFORCED,

    FOREIGN KEY (aldeia_id)
        REFERENCES `{project_id}.core.aldeias` (aldeia_id)
        NOT ENFORCED,

    FOREIGN KEY (freguesia_id)
        REFERENCES `{project_id}.core.freguesias` (freguesia_id)
        NOT ENFORCED
)
OPTIONS (
    description = 'Associative table between villages and civil parishes'
)
AS

WITH source_data AS (

    SELECT
        aldeia_id,
        freguesia,
        concelho,
        distrito,
        mapping_method,
        source_url

    FROM `{project_id}.staging.stg_aldeia_geografia`

    WHERE mapping_status = 'RESOLVED'

),

final AS (

    SELECT
        a.aldeia_id,
        f.freguesia_id,
        s.mapping_method,
        s.source_url

    FROM source_data AS s

    LEFT JOIN `{project_id}.core.aldeias` AS a
        ON s.aldeia_id = a.aldeia_id

    LEFT JOIN `{project_id}.core.distritos` AS d
        ON s.distrito = d.nome_distrito

    LEFT JOIN `{project_id}.core.concelhos` AS c
        ON s.concelho = c.nome_concelho
        AND d.distrito_id = c.distrito_id

    LEFT JOIN `{project_id}.core.freguesias` AS f
        ON s.freguesia = f.nome_freguesia
        AND c.concelho_id = f.concelho_id

)

SELECT *
FROM final;