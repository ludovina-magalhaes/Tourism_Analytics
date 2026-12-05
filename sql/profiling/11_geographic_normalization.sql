-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Profiling
-- Description: Geographic normalization analysis
-- Grain: One row per village-parish association
-- ==================================================

SELECT
    aldeia_id,
    nome_aldeia,

    freguesia_original,

    TRIM(freguesia) AS freguesia_normalizada,

    concelho_original,
    distrito,
    nuts_iii,
    nuts_ii

FROM
    `{project_id}.staging.stg_aldeias_clean`

CROSS JOIN UNNEST(
    SPLIT(freguesia_original, ';')
) AS freguesia

ORDER BY
    aldeia_id,
    freguesia_normalizada;