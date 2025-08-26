{{ config(materialized='view') }}

-- Quality-validated facility analysis data
-- Filters for facilities with valid scores and denominators
SELECT *
FROM {{ ref('int_facility_visits_enriched') }}
WHERE has_score = TRUE 
  AND valid_denom = TRUE