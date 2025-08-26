{{ config(materialized='view') }}

WITH params AS (SELECT p95_rate FROM {{ ref('int_statistical_parameters') }}),
base AS (
  SELECT
    s.*,
    score IS NOT NULL      AS has_score,
    denominator >= 30      AS valid_denom,
    CASE
      WHEN overall_rating IS NULL THEN 'Unrated'
      WHEN overall_rating <= 2    THEN '1-2'
      WHEN overall_rating = 3     THEN '3'
      ELSE '4-5'
    END                   AS rating_band,
    CONCAT(state,' | ',hospital_type,' | ',hospital_ownership)
                           AS cohort_key,
    SAFE_DIVIDE(num_facility_readm_measures_worse,
                num_facility_readm_measures_better+num_facility_readm_measures_no_diff+num_facility_readm_measures_worse) AS readm_worse_share
  FROM {{ ref('int_facility_visits_with_flags') }} s
),
wins AS (
  SELECT
    b.*,
    LEAST(b.score, p.p95_rate) AS score_capped
  FROM base b
  CROSS JOIN params p
)
SELECT
  w.*,
  d.delta_rate,
  d.stability_flag
FROM wins w
LEFT JOIN {{ ref('int_facility_performance_changes') }} d
ON w.facility_id = d.facility_id