{{ config(materialized='view') }}

-- facility risk index calculation
-- Combines percentile ranking, gap analysis, and readmission outcome trends
-- Provides 0-100 risk score with 90+ threshold indicating high-risk facilities

WITH
param AS (
  SELECT
    APPROX_QUANTILES(score, 101)[OFFSET(5)]  AS p5_rate,
    APPROX_QUANTILES(score, 101)[OFFSET(95)] AS p95_rate,
    30 AS min_denom
  FROM {{ ref('int_facility_visits_outliers_removed') }}
),

visits_qc AS (
  SELECT
    v.*,
    GREATEST(p.p5_rate, LEAST(v.score, p.p95_rate)) AS score_winsor
  FROM {{ ref('int_facility_visits_outliers_removed') }} v
  CROSS JOIN param p
  WHERE v.denominator >= p.min_denom
),

cohort_stats AS (
  SELECT
    CONCAT(state, '|', hospital_type, '|', hospital_ownership) AS cohort_key,
    APPROX_QUANTILES(score_winsor, 101)[OFFSET(50)] AS cohort_median,
    APPROX_QUANTILES(score_winsor, 101)[OFFSET(25)] AS p25,
    APPROX_QUANTILES(score_winsor, 101)[OFFSET(75)] AS p75
  FROM visits_qc
  GROUP BY cohort_key
),

scored AS (
  SELECT
    v.*,
    s.cohort_median, s.p25, s.p75,
    NTILE(100) OVER (
      PARTITION BY s.cohort_key
      ORDER BY v.score_winsor DESC
    ) AS pct_rank,
    SAFE_DIVIDE(
      num_facility_readm_measures_worse,
      num_facility_readm_measures_better + num_facility_readm_measures_no_diff + num_facility_readm_measures_worse
    ) AS worse_share
  FROM visits_qc v
  JOIN cohort_stats s
    ON s.cohort_key = CONCAT(v.state, '|', v.hospital_type, '|', v.hospital_ownership)
),

calc AS (
  SELECT
    facility_id, state, hospital_type, hospital_ownership,
    start_date, denominator,
    score_winsor AS rate_adj,
    pct_rank AS percentile_cohort,
    LEAST(100, GREATEST(0,
      100 * SAFE_DIVIDE(score_winsor - cohort_median, NULLIF(p75 - p25, 0))
    )) AS gap_component,
    100 * worse_share AS worse_component,
    ROUND(
        0.50 * pct_rank
      + 0.30 * LEAST(100, GREATEST(0,
           100 * SAFE_DIVIDE(score_winsor - cohort_median, NULLIF(p75 - p25, 0))
        ))
      + 0.20 * 100 * worse_share
    , 1) AS risk_index
  FROM scored
)

SELECT
  *,
  risk_index >= 90 AS high_risk_flag
FROM calc
ORDER BY risk_index DESC