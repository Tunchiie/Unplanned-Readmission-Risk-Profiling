{{ config(materialized='view') }}

-- Latest period facility data with risk scoring
-- Shows most recent performance snapshot for each facility
-- Used for current state analysis and real-time dashboards

WITH latest_period AS (
  SELECT MAX(start_date) AS max_date
  FROM {{ ref('int_facility_visits_outliers_removed') }}
),

latest_data AS (
  SELECT 
    v.*
  FROM {{ ref('int_facility_visits_outliers_removed') }} v
  CROSS JOIN latest_period lp
  WHERE v.start_date = lp.max_date
    AND v.denominator >= 50  -- Minimum volume for reliability
)

SELECT * FROM latest_data