{{ config(materialized='table') }}

-- Calendar dimension for 6-month reporting periods
-- Supports longitudinal analysis and trend reporting

SELECT 
  DATE '2021-01-01' + INTERVAL x*6 MONTH AS period_start,
  DATE '2021-01-01' + INTERVAL (x+1)*6 MONTH - INTERVAL 1 DAY AS period_end,
  CONCAT('H', MOD(x, 2) + 1, ' ', EXTRACT(YEAR FROM DATE '2021-01-01' + INTERVAL x*6 MONTH)) AS period_name,
  x AS period_sequence
FROM UNNEST(GENERATE_ARRAY(0, 20)) AS x