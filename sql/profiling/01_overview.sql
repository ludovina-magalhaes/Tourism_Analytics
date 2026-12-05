-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Dataset Overview
-- ==================================================

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT OBJECTID) AS distinct_ids,
    COUNT(DISTINCT Denominacao) AS distinct_villages,
    COUNT(DISTINCT Freguesia) AS distinct_parish_values,
    COUNT(DISTINCT Concelho) AS distinct_municipality_values,
    COUNT(DISTINCT Distrito) AS distinct_district_values,
    COUNT(DISTINCT NUTSIII) AS distinct_nuts_iii,
    COUNT(DISTINCT NUTSII) AS distinct_nuts_ii,
    COUNT(DISTINCT EntidadeGestora) AS distinct_entities,
    COUNT(DISTINCT RedeAldeias) AS distinct_networks,
    COUNT(DISTINCT ERT) AS distinct_ert

FROM `{project_id}.raw.aldeias_montanha`;