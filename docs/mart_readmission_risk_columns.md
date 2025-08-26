# Readmission Risk Mart - Column Documentation

This document describes all columns in the `mart_readmission_risk` data mart.

## Hospital Profile
- **facility_id**: Unique identifier for the hospital facility
- **facility_name**: Full name of the hospital
- **state**: State where the hospital is located
- **hospital_type**: Type of hospital (e.g., Acute Care, Critical Access)
- **hospital_ownership**: Ownership structure (Government, Non-profit, Proprietary)

## CMS Measure Details
- **measure_id**: CMS measure identifier (e.g., READM-30-AMI-HRRP)
- **measure_name**: Full descriptive name of the CMS measure
- **condition_category**: Clinical condition grouping:
  - Acute Myocardial Infarction
  - Heart Failure
  - Pneumonia
  - Hospital-Wide
  - COPD
  - Orthopedic
  - Other

## Risk-Adjusted Performance Analysis
- **readmission_score**: CMS risk-adjusted readmission score
- **risk_category**: Clinical risk tier classification:
  - Very Low Risk (≤-10)
  - Low Risk (≤-5)
  - Average Risk (≤5)
  - High Risk (≤10)
  - Very High Risk (>10)
  - Unknown Risk
- **low_estimate**: Lower bound of confidence interval
- **high_estimate**: Upper bound of confidence interval
- **confidence_interval_width**: Width of confidence interval (high_estimate - low_estimate)
- **confidence_level**: Statistical reliability evaluation:
  - High Confidence (≤5 width)
  - Medium Confidence (≤10 width)
  - Low Confidence (>10 width)

## National Benchmarking
- **compare_to_national**: CMS comparison text to national average
- **national_comparison**: Standardized comparison assessment:
  - Better than National
  - Same as National
  - Worse than National
  - Unknown
- **comparison_score**: Numeric comparison score (1 = Better, 0 = Same, -1 = Worse)

## Competitive Positioning
- **performance_rank_by_measure**: Hospital's rank within this specific measure
- **total_hospitals_for_measure**: Total hospitals reporting this measure
- **performance_percentile**: Percentile rank (0-100) for performance

## Patient Volume & Outcomes
- **total_eligible_patients**: Total patients eligible for the measure (denominator)
- **patients_in_measure**: Number of patients included in measure calculation
- **patients_returned**: Number of patients who were readmitted
- **actual_return_rate_pct**: Actual readmission rate percentage

## Measurement Period
- **start_date**: Start date of the measurement period
- **end_date**: End date of the measurement period  
- **measurement_period_days**: Length of measurement period in days

## Quality Flags & Alerts
- **quality_flag**: Data quality and performance alerts:
  - Missing Score
  - Low Volume (<25 patients)
  - High Uncertainty (>20 CI width)
  - Bottom Decile (≤10th percentile)
  - Top Decile (≥90th percentile)
  - Standard
- **high_risk_alert**: Boolean flag for facilities with both worse than national performance AND high/very high risk category

## System Fields
- **updated_at**: Timestamp when the record was last updated