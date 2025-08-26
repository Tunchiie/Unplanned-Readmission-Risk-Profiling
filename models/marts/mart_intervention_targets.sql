{{ config(materialized='view') }}

-- High-priority intervention targets for quality improvement initiatives
-- Identifies high-risk, high-volume facilities requiring immediate attention
-- Prioritized by risk score and patient volume impact

WITH risk_assessment AS (
  SELECT *
  FROM {{ ref('int_facility_risk_scores') }}
  WHERE high_risk_flag = TRUE
    AND denominator >= 1000  -- High volume threshold
),

prioritized AS (
  SELECT
    *,
    -- Calculate potential impact score
    ROUND(risk_index * LOG(denominator), 1) AS impact_score,
    
    -- Estimate patients at risk
    ROUND(denominator * rate_adj) AS estimated_patients_at_risk,
    
    -- Priority tier assignment
    CASE 
      WHEN risk_index >= 95 AND denominator >= 2000 THEN 'Tier 1 - Immediate'
      WHEN risk_index >= 90 AND denominator >= 1500 THEN 'Tier 2 - Urgent' 
      WHEN risk_index >= 90 AND denominator >= 1000 THEN 'Tier 3 - Priority'
      ELSE 'Tier 4 - Standard'
    END AS intervention_priority
  FROM risk_assessment
)

SELECT
  -- Facility identification
  facility_id,
  state,
  hospital_type,
  hospital_ownership,
  
  -- Risk metrics
  risk_index,
  percentile_cohort,
  gap_component,
  worse_component,
  
  -- Volume and impact
  denominator AS patient_volume,
  estimated_patients_at_risk,
  impact_score,
  intervention_priority,
  
  -- Performance context
  rate_adj AS adjusted_readmission_rate,
  start_date AS measurement_period,
  
  CURRENT_TIMESTAMP() AS analysis_date

FROM prioritized
ORDER BY impact_score DESC, risk_index DESC