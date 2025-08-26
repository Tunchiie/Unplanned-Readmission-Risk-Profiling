{{ config(materialized='table') }}

-- National benchmarking statistics for facility performance comparison
-- Provides system-wide percentiles and thresholds for risk assessment
-- Updated as part of regular data refresh cycle

SELECT
  COUNT(*) AS n_facilities,
  AVG(score_capped) AS mean_rate,
  APPROX_QUANTILES(score_capped, 101)[OFFSET(50)] AS median_rate,
  APPROX_QUANTILES(score_capped, 101)[OFFSET(90)] AS p90_threshold,
  APPROX_QUANTILES(score_capped, 101)[OFFSET(95)] AS p95_threshold,
  STDDEV(score_capped) AS rate_std_dev,
  CURRENT_TIMESTAMP() AS calculated_at
FROM {{ ref('int_facility_visits_current_period') }}