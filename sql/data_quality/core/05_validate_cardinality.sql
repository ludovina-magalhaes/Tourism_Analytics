WITH source_data AS (

    SELECT *
    FROM `{project_id}.core.aldeia_geografia`

),

distinct_associations AS (

    SELECT DISTINCT
        aldeia_id,
        freguesia_id

    FROM source_data

)

SELECT
    COUNT(*) AS total_associations,

    COUNT(DISTINCT aldeia_id) AS total_aldeias,

    COUNT(DISTINCT freguesia_id) AS total_freguesias,

    (
        SELECT COUNT(*)
        FROM distinct_associations
    ) AS unique_associations,

    COUNT(*) - (
        SELECT COUNT(*)
        FROM distinct_associations
    ) AS duplicate_associations,

    COUNTIF(
        aldeia_id IS NULL
        OR freguesia_id IS NULL
    ) AS null_keys,

    COUNTIF(
        mapping_method = 'DIRECT'
    ) AS direct_mappings,

    COUNTIF(
        mapping_method = 'INTERNAL_REFERENCE'
    ) AS internal_mappings,

    COUNTIF(
        mapping_method = 'EXTERNAL_REFERENCE'
    ) AS external_mappings

FROM source_data;