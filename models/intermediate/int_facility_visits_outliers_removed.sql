{{ config(materialized='view') }}

-- Clean facility visits data with basic quality filters applied
-- Removes extreme outliers and applies minimum denominator thresholds
-- Used as foundation for risk analysis and performance benchmarking

WITH base_data AS (
  SELECT *
  FROM {{ ref('int_facility_visits_enriched') }}
  WHERE has_score = TRUE
    AND valid_denom = TRUE
),

outlier_params AS (
  SELECT
    APPROX_QUANTILES(score, 101)[OFFSET(5)]  AS p5_rate,
    APPROX_QUANTILES(score, 101)[OFFSET(95)] AS p95_rate,
    30 AS min_denom  -- Minimum denominator for statistical reliability
  FROM base_data
),

cleaned AS (
  SELECT v.*
  FROM base_data v
  CROSS JOIN outlier_params p
  WHERE v.denominator >= p.min_denom
    AND v.score BETWEEN p.p5_rate AND p.p95_rate
    AND NOT COALESCE(v.stability_flag, FALSE)  -- Exclude unstable facilities
)

SELECT * FROM cleaned