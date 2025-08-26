{{ config(materialized='table') }}

-- Statistical parameters for outlier detection and quality control
SELECT 
    APPROX_QUANTILES(score, 101)[OFFSET(95)] AS p95_rate,
    APPROX_QUANTILES(score, 101)[OFFSET(5)]  AS p5_rate,
    200 AS denom_cut,
    30  AS min_denom_threshold
FROM {{ ref('int_facility_visits_joined') }}
WHERE score IS NOT NULL