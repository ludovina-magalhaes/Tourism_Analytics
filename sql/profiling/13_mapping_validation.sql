-- ==================================================
-- Project: Tourism Analytics Platform
-- Layer: Data Profiling
-- Description: Geographic mapping validation
-- ==================================================

SELECT
    mapping_method,
    mapping_status,
    COUNT(*) AS total_associations

FROM
    `{project_id}.staging.stg_aldeia_geografia`

GROUP BY
    mapping_method,
    mapping_status

ORDER BY
    mapping_method;