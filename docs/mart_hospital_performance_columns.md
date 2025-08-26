# Hospital Performance Mart - Column Documentation

This document describes all columns in the `mart_hospital_performance` data mart.

## Core Hospital Identification
- **facility_id**: Unique identifier for the hospital facility
- **facility_name**: Full name of the hospital
- **address**: Street address of the hospital
- **city**: City where the hospital is located (renamed from city_town)
- **state**: State where the hospital is located
- **zip_code**: ZIP code of the hospital location
- **county**: County where the hospital is located (renamed from county_parish)
- **phone_number**: Hospital contact phone number

## Operational Profile
- **hospital_type**: Type of hospital (e.g., Acute Care, Critical Access)
- **hospital_ownership**: Ownership structure (Government, Non-profit, Proprietary)
- **emergency_services**: Whether the hospital provides emergency services (Yes/No)
- **birthday_friendly**: Indicates if the hospital is birthday-friendly

## CMS Star Rating & Performance Classification
- **overall_rating**: CMS overall star rating (1-5 stars)
- **overall_rating_footnote**: Additional notes about the rating
- **performance_tier**: Calculated performance classification:
  - High Performance (≥4 stars)
  - Average Performance (≥3 stars)
  - Below Average Performance (≥2 stars)
  - Poor Performance (1 star)
  - Not Rated

## Quality Performance Percentages
- **mortality_performance_pct**: Percentage of mortality measures performing better than national average
- **safety_performance_pct**: Percentage of safety measures performing better than national average
- **readmission_performance_pct**: Percentage of readmission measures performing better than national average

## Mortality Measures
- **mortality_measures_total**: Total number of mortality measures for the facility
- **mortality_measures_better**: Count of mortality measures better than national average
- **mortality_measures_worse**: Count of mortality measures worse than national average

## Safety Measures
- **safety_measures_total**: Total number of safety measures for the facility
- **safety_measures_better**: Count of safety measures better than national average
- **safety_measures_worse**: Count of safety measures worse than national average

## Readmission Measures
- **readmission_measures_total**: Total number of readmission measures for the facility
- **readmission_measures_better**: Count of readmission measures better than national average
- **readmission_measures_worse**: Count of readmission measures worse than national average

## Patient Census & Outcomes
- **total_patient_volume**: Total patient denominator across all measures
- **total_patients_measured**: Total patients included in quality measures
- **total_patient_returns**: Total patient returns/readmissions
- **patient_return_rate_pct**: Percentage of patients who returned (readmission rate)

## Risk-Adjusted Performance Distribution
- **avg_readmission_score**: Average readmission risk-adjusted score
- **min_readmission_score**: Minimum readmission score across measures
- **max_readmission_score**: Maximum readmission score across measures
- **stddev_readmission_score**: Standard deviation of readmission scores
- **median_readmission_score**: Median readmission score

## National Benchmarking
- **measures_better_than_national**: Count of measures performing better than national
- **measures_worse_than_national**: Count of measures performing worse than national
- **measures_average_national**: Count of measures performing average compared to national
- **total_readmission_measures**: Total readmission measures reported

## Data Quality Metrics
- **score_completeness_pct**: Percentage of measures with valid scores
- **patient_data_completeness_pct**: Percentage of measures with patient counts
- **total_measures_reported**: Total number of measures reported by the facility

## System Fields
- **updated_at**: Timestamp when the record was last updated