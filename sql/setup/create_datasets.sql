-- ==================================================
-- Project: Tourism Analytics Platform
-- Phase: Data Warehouse Setup
-- Description: Create BigQuery datasets
-- ==================================================

-- RAW
CREATE SCHEMA IF NOT EXISTS `{project_id}.raw`
OPTIONS (
    location = '{location}',
    description = 'Original source data without transformations'
);

-- STAGING
CREATE SCHEMA IF NOT EXISTS `{project_id}.staging`
OPTIONS (
    location = '{location}',
    description = 'Cleaned and standardized data'
);

-- CORE
CREATE SCHEMA IF NOT EXISTS `{project_id}.core`
OPTIONS (
    location = '{location}',
    description = 'Normalized relational data model'
);

-- MARTS
CREATE SCHEMA IF NOT EXISTS `{project_id}.marts`
OPTIONS (
    location = '{location}',
    description = 'Dimensional models and business analytics'
);