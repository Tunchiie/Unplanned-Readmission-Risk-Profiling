{{ config(materialized='view') }}

-- Facility visits with specialty hospital classification
-- Adds business logic flags for hospital categorization
SELECT
  v.*,
  hospital_type IN ('Childrens',
                   'Acute Care - Veterans Administration', 
                   'Acute Care - Department of Defense') AS specialty_flag,
  denominator >= 50 AS meets_volume_threshold
FROM {{ ref('int_facility_visits_joined') }} v
WHERE score IS NOT NULL
  AND denominator >= 30  -- Basic quality threshold