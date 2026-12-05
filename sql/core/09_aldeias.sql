CREATE OR REPLACE TABLE
    `{project_id}.core.aldeias`
(
    aldeia_id INT64 NOT NULL
        OPTIONS(description = 'Original source village identifier'),

    entidade_id STRING NOT NULL
        OPTIONS(description = 'Reference to management entity'),

    rede_id STRING NOT NULL
        OPTIONS(description = 'Reference to tourism network'),

    ert_id STRING NOT NULL
        OPTIONS(description = 'Reference to regional tourism entity'),

    nome_aldeia STRING NOT NULL
        OPTIONS(description = 'Mountain village name'),

    coordinate_x FLOAT64 NOT NULL
        OPTIONS(description = 'Original X coordinate'),

    coordinate_y FLOAT64 NOT NULL
        OPTIONS(description = 'Original Y coordinate'),

    fiabilidade_geo STRING
        OPTIONS(description = 'Geographic reliability classification'),

    PRIMARY KEY (aldeia_id) NOT ENFORCED,

    FOREIGN KEY (entidade_id)
        REFERENCES `{project_id}.core.entidades_gestoras` (entidade_id)
        NOT ENFORCED,

    FOREIGN KEY (rede_id)
        REFERENCES `{project_id}.core.redes_aldeias` (rede_id)
        NOT ENFORCED,

    FOREIGN KEY (ert_id)
        REFERENCES `{project_id}.core.ert` (ert_id)
        NOT ENFORCED
)
OPTIONS (
    description = 'Normalized mountain villages master entity'
)
AS

WITH source_data AS (

    SELECT
        a.aldeia_id,
        a.nome_aldeia,
        a.coordinate_x,
        a.coordinate_y,
        a.fiabilidade_geo,
        s.nome_entidade,
        s.nome_rede,
        s.nome_ert

    FROM `{project_id}.staging.stg_aldeias_montanha` AS a

    LEFT JOIN `{project_id}.staging.stg_aldeias_clean` AS s
        ON a.aldeia_id = s.aldeia_id

),

final AS (

    SELECT
        s.aldeia_id,
        e.entidade_id,
        r.rede_id,
        t.ert_id,
        s.nome_aldeia,
        s.coordinate_x,
        s.coordinate_y,
        s.fiabilidade_geo

    FROM source_data AS s

    LEFT JOIN `{project_id}.core.entidades_gestoras` AS e
        ON s.nome_entidade = e.nome_entidade

    LEFT JOIN `{project_id}.core.redes_aldeias` AS r
        ON s.nome_rede = r.nome_rede

    LEFT JOIN `{project_id}.core.ert` AS t
        ON s.nome_ert = t.nome_ert

)

SELECT *
FROM final;