{{ config(materialized='table') }}

WITH periods AS (
  SELECT DISTINCT start_date
  FROM   {{ ref('int_facility_visits_joined') }}
)
SELECT
  p1.start_date  AS period_start,
  DATE_ADD(p1.start_date, INTERVAL 6 MONTH) AS expected_next,
  p2.start_date  AS actual_next,
  p2.start_date IS NULL                     AS gap_flag
FROM periods p1
LEFT JOIN periods p2
  ON p2.start_date = DATE_ADD(p1.start_date, INTERVAL 6 MONTH)
ORDER BY period_start
