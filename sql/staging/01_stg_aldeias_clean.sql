-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: STAGING
-- Model: stg_aldeias_clean
-- Description: Data cleaning and standardization
-- Grain: One row per source village
-- ==================================================

CREATE OR REPLACE TABLE
    `{project_id}.staging.stg_aldeias_clean`

OPTIONS (
    description = 'Cleaned and standardized mountain villages data'
)

AS

WITH source_data AS (

    SELECT *
    FROM `{project_id}.raw.aldeias_montanha`

),

cleaned AS (

    SELECT

        -- Primary identifier

        SAFE_CAST(OBJECTID AS INT64)
            AS aldeia_id,

        -- Village attributes

        NULLIF(
            REGEXP_REPLACE(TRIM(Denominacao), r'\s+', ' '),
            ''
        ) AS nome_aldeia,

        -- Original spatial coordinates

        SAFE_CAST(X AS FLOAT64)
            AS coordinate_x,

        SAFE_CAST(Y AS FLOAT64)
            AS coordinate_y,

        NULLIF(TRIM(FiabilidadeGeo), '')
            AS fiabilidade_geo,

        -- Management entity

        NULLIF(
            REGEXP_REPLACE(TRIM(EntidadeGestora), r'\s+', ' '),
            ''
        ) AS nome_entidade,

        CASE
            WHEN UPPER(TRIM(E_mail))
                IN ('', '-', 'N/A', 'NA', 'NULL')
                THEN NULL

            ELSE TRIM(E_mail)

        END AS email,

        COALESCE(
            REGEXP_EXTRACT(
                Link,
                r'(?i)href\s*=\s*["\x27]([^"\x27]+)["\x27]'
            ),

            REGEXP_EXTRACT(
                TRIM(Link),
                r'(?i)^(https?://[^\s<>"]+)$'
            )

        ) AS website_url,

        NULLIF(
            REGEXP_REPLACE(
                TRIM(Endereco_ent_gest),
                r'\s+',
                ' '
            ),
            ''
        ) AS endereco_entidade,

        NULLIF(TRIM(Codigo_postal), '')
            AS codigo_postal,

        NULLIF(TRIM(Localidade_CP), '')
            AS localidade_postal,

        -- Geographic attributes

        NULLIF(
            REGEXP_REPLACE(TRIM(Freguesia), r'\s+', ' '),
            ''
        ) AS freguesia_original,

        NULLIF(
            REGEXP_REPLACE(TRIM(Concelho), r'\s+', ' '),
            ''
        ) AS concelho_original,

        NULLIF(TRIM(Distrito), '')
            AS distrito,

        NULLIF(TRIM(NUTSIII), '')
            AS nuts_iii,

        NULLIF(TRIM(NUTSII), '')
            AS nuts_ii,

        -- Tourism attributes

        NULLIF(
            REGEXP_REPLACE(TRIM(RedeAldeias), r'\s+', ' '),
            ''
        ) AS nome_rede,

        NULLIF(
            REGEXP_REPLACE(TRIM(ERT), r'\s+', ' '),
            ''
        ) AS nome_ert

    FROM source_data

)

SELECT *
FROM cleaned;