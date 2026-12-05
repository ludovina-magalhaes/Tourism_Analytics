-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Profiling
-- Analysis: Geographic Coordinates Validation
-- ==================================================

WITH coordinates AS (

    SELECT
        SAFE_CAST(OBJECTID AS INT64) AS aldeia_id,
        Denominacao AS nome_aldeia,
        SAFE_CAST(X AS FLOAT64) AS coordinate_x,
        SAFE_CAST(Y AS FLOAT64) AS coordinate_y

    FROM `{project_id}.raw.aldeias_montanha`

)

SELECT
    COUNT(*) AS total_records,

    COUNTIF(
        coordinate_x IS NULL
        OR coordinate_y IS NULL
    ) AS missing_coordinates,

    COUNTIF(
        IS_NAN(coordinate_x)
        OR IS_NAN(coordinate_y)
        OR IS_INF(coordinate_x)
        OR IS_INF(coordinate_y)
    ) AS non_finite_coordinates,

    COUNTIF(
        coordinate_x = 0
        AND coordinate_y = 0
    ) AS zero_coordinates,

    COUNT(DISTINCT coordinate_x) AS distinct_x,

    COUNT(DISTINCT coordinate_y) AS distinct_y,

    MIN(coordinate_x) AS min_x,
    MAX(coordinate_x) AS max_x,

    MIN(coordinate_y) AS min_y,
    MAX(coordinate_y) AS max_y,

    COUNTIF(
        coordinate_x BETWEEN -180 AND 180
        AND coordinate_y BETWEEN -90 AND 90
    ) AS within_wgs84_range,

    COUNTIF(
        coordinate_x BETWEEN -20037508.35 AND 20037508.35
        AND coordinate_y BETWEEN -20037508.35 AND 20037508.35
    ) AS within_web_mercator_range

FROM coordinates;