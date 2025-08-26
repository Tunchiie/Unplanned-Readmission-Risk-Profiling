{{ config(materialized='table') }}

WITH src AS (
  SELECT
    facility_id,
    state,
    hospital_type,
    CASE
      WHEN REGEXP_CONTAINS(hospital_ownership, r'(?i)non-profit')      THEN 'Non-Profit'
      WHEN REGEXP_CONTAINS(hospital_ownership, r'(?i)proprietary|physician')
                                                               THEN 'For-Profit'
      WHEN REGEXP_CONTAINS(hospital_ownership, r'(?i)government')      THEN 'Government'
      ELSE 'Other'
    END AS ownership_grp
  FROM {{ ref('int_facility_visits_with_flags') }}
)
SELECT
  facility_id,
  state,
  hospital_type,
  ownership_grp,
  CONCAT(state,'|',hospital_type,'|',ownership_grp) AS cohort_key
FROM src
