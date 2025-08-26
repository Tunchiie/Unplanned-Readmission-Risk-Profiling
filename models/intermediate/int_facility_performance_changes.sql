{{ config(materialized='table') }}

WITH latest_date AS (
  SELECT MAX(start_date) AS max_dt
  FROM {{ ref('int_facility_visits_joined') }}
),
prev_date AS (
  SELECT MAX(start_date) AS prev_dt
  FROM   {{ ref('int_facility_visits_joined') }}
  WHERE  start_date < (SELECT max_dt FROM latest_date)
),
latest AS (
  SELECT facility_id, score AS latest_score
  FROM   {{ ref('int_facility_visits_joined') }}
  WHERE  start_date = (SELECT max_dt FROM latest_date)
),
prev AS (
  SELECT facility_id, score AS prev_score
  FROM   {{ ref('int_facility_visits_joined') }}
  WHERE  start_date = (SELECT prev_dt FROM prev_date)
)
SELECT
  l.facility_id,
  l.latest_score,
  p.prev_score,
  l.latest_score - p.prev_score           AS delta_rate,
  ABS(l.latest_score - p.prev_score) >= 1 AS stability_flag
FROM latest l
JOIN prev  p 
ON l.facility_id = p.facility_id
WHERE l.latest_score IS NOT NULL
  AND p.prev_score IS NOT NULL