# Geographic Analysis Mart - Column Documentation

This document describes all columns in the `mart_geographic_analysis` data mart.

## State Market Identification
- **state**: State abbreviation (primary geographic identifier)

## Healthcare Infrastructure Metrics
- **total_hospitals**: Total number of hospitals in the state
- **hospitals_with_emergency**: Number of hospitals offering emergency services
- **government_hospitals**: Count of government-owned hospitals
- **proprietary_hospitals**: Count of for-profit/proprietary hospitals
- **nonprofit_hospitals**: Count of non-profit hospitals
- **hospitals_per_1k_patients**: Hospital density per 1,000 patients (accessibility metric)

## CMS Quality Performance & Rankings
- **avg_hospital_rating**: Average CMS star rating across all hospitals in state
- **high_rated_hospitals**: Count of hospitals with ≥4 star ratings
- **low_rated_hospitals**: Count of hospitals with ≤2 star ratings
- **state_quality_rank**: State's rank by average hospital rating (1 = best)
- **quality_percentile_rank**: State's percentile rank for quality (0-100)

## Regional Readmission Risk Analysis
- **avg_readmission_score**: Average risk-adjusted readmission score for the state
- **stddev_readmission_score**: Standard deviation of readmission scores (variability measure)
- **best_readmission_score**: Best (lowest) readmission score in the state
- **worst_readmission_score**: Worst (highest) readmission score in the state
- **state_readmission_rank**: State's rank by average readmission performance (1 = best)

## Care Delivery Volume & Patient Outcomes
- **total_patient_volume**: Aggregate patient volume across all state hospitals
- **total_patients_measured**: Total patients included in quality measures
- **total_patient_returns**: Total patient readmissions across state
- **state_return_rate_pct**: Overall state readmission rate percentage

## State Performance vs National Benchmarks
- **hospitals_better_than_national**: Count of hospitals performing better than national average
- **hospitals_worse_than_national**: Count of hospitals performing worse than national average
- **pct_better_than_national**: Percentage of state hospitals better than national average

## Multi-Domain Quality Performance Averages
- **avg_mortality_performance_pct**: Average percentage of mortality measures better than national
- **avg_safety_performance_pct**: Average percentage of safety measures better than national
- **avg_readmission_performance_pct**: Average percentage of readmission measures better than national

## Market Strategy & Positioning Insights
- **regional_performance_classification**: State's overall performance tier:
  - Top Performing Region (≥80th percentile)
  - Above Average Region (≥60th percentile)
  - Average Region (≥40th percentile)
  - Below Average Region (≥20th percentile)
  - Bottom Performing Region (<20th percentile)
- **healthcare_access_level**: Healthcare accessibility assessment:
  - High Access (≥2.0 hospitals per 1k patients)
  - Moderate Access (≥1.0 hospitals per 1k patients)
  - Limited Access (≥0.5 hospitals per 1k patients)
  - Very Limited Access (<0.5 hospitals per 1k patients)
- **improvement_opportunity**: Market improvement potential:
  - High Improvement Opportunity (more hospitals worse than better vs national)
  - Moderate Improvement Opportunity (equal hospitals worse and better vs national)
  - Low Improvement Opportunity (more hospitals better than worse vs national)

## Competitive State Rankings
- **state_hospital_count_rank**: State's rank by total number of hospitals
- **state_volume_rank**: State's rank by total patient volume

## System Fields
- **updated_at**: Timestamp when the record was last updated

## Geographic Analysis Use Cases
This mart supports analysis of:
- Regional healthcare quality variations
- State-level market opportunities
- Healthcare accessibility assessment
- Policy and regulatory impact analysis
- Resource allocation decisions
- Competitive market analysis by geography