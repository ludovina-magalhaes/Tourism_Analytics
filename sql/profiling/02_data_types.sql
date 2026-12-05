-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Data Type Validation
-- ==================================================

SELECT
    COUNT(*) AS total_records,

    COUNTIF(
        OBJECTID IS NOT NULL
        AND SAFE_CAST(OBJECTID AS INT64) IS NULL
    ) AS invalid_objectid,

    COUNTIF(
        X IS NOT NULL
        AND SAFE_CAST(X AS FLOAT64) IS NULL
    ) AS invalid_coordinate_x,

    COUNTIF(
        Y IS NOT NULL
        AND SAFE_CAST(Y AS FLOAT64) IS NULL
    ) AS invalid_coordinate_y

FROM `{project_id}.raw.aldeias_montanha`;