-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Attribute Cardinality
-- ==================================================

WITH unpivoted_data AS (

    SELECT
        attribute,
        value

    FROM `{project_id}.raw.aldeias_montanha`

    UNPIVOT INCLUDE NULLS (
        value FOR attribute IN (
            X,
            Y,
            OBJECTID,
            Denominacao,
            EntidadeGestora,
            E_mail,
            Link,
            Endereco_ent_gest,
            Codigo_postal,
            Localidade_CP,
            FiabilidadeGeo,
            Freguesia,
            Concelho,
            RedeAldeias,
            Distrito,
            NUTSIII,
            NUTSII,
            ERT
        )
    )
),

profile AS (

    SELECT
        attribute,

        COUNT(*) AS total_records,

        COUNT(value) AS non_null_values,

        COUNT(DISTINCT value) AS distinct_values

    FROM unpivoted_data

    GROUP BY attribute
)

SELECT
    attribute,

    total_records,

    non_null_values,

    distinct_values,

    non_null_values - distinct_values
        AS repeated_values,

    ROUND(
        100 * SAFE_DIVIDE(
            distinct_values,
            non_null_values
        ),
        2
    ) AS distinct_pct,

    CASE
        WHEN distinct_values = 0
            THEN 'ALL_NULL'

        WHEN distinct_values = 1
            THEN 'CONSTANT'

        WHEN distinct_values = total_records
            THEN 'UNIQUE'

        ELSE 'REPEATED'

    END AS cardinality_type

FROM profile

ORDER BY distinct_values DESC, attribute;