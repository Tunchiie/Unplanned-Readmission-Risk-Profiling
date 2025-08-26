# Quality Measures Mart - Column Documentation

This document describes all columns in the `mart_quality_measures` data mart.

## Hospital Identifiers
- **facility_id**: Unique identifier for the hospital facility
- **facility_name**: Full name of the hospital
- **state**: State where the hospital is located
- **hospital_type**: Type of hospital (e.g., Acute Care, Critical Access)

## Quality Measure Taxonomy
- **measure_domain**: High-level quality domain:
  - Mortality
  - Safety
  - Readmission
  - Overall Quality
- **measure_category**: Category within the domain:
  - Overall Mortality Performance
  - Overall Safety Performance
  - Overall Readmission Performance
  - Heart Attack Readmission
  - Heart Failure Readmission
  - Pneumonia Readmission
  - Hospital-Wide Readmission
  - Other Readmission
  - Hospital Star Rating
- **measure_name**: Specific measure name (e.g., "Mortality Measures Better Than National")

## Core Performance Values
- **measure_value**: Primary numeric value for the measure
- **measure_total**: Total possible value or denominator
- **performance_percentage**: Calculated percentage (measure_value/measure_total * 100)
- **measure_type**: Type of measure:
  - count (for aggregate counts)
  - score (for risk-adjusted scores)
  - rating (for star ratings)

## Risk-Adjusted Scores (for score-type measures)
- **measure_score**: CMS risk-adjusted score
- **confidence_lower**: Lower bound of confidence interval
- **confidence_upper**: Upper bound of confidence interval
- **confidence_interval_width**: Width of confidence interval (confidence_upper - confidence_lower)

## Comparative Performance
- **performance_percentile_rank**: Percentile rank (0-100) compared to all hospitals with same measure
- **performance_tier**: Performance classification:
  - Excellent
  - Good
  - Average
  - Poor
  - Unknown

## Quality Flags & Alerts
- **quality_flag**: Data quality and performance indicators:
  - High Uncertainty (>20 CI width for scores)
  - Low Volume (<3 total measures for counts)
  - Concerning Performance (>50% worse measures)
  - Exemplary Performance (>75% better measures)
- **requires_attention**: Boolean flag for poor performance or concerning trends
- **exemplary_performance**: Boolean flag for excellent performance

## System Fields
- **updated_at**: Timestamp when the record was last updated

## Notes on Measure Types

### Count Measures
- Aggregate counts of measures better/worse than national average
- Performance percentage calculated as (better measures / total measures) * 100
- Performance tiers based on percentage thresholds

### Score Measures  
- Individual CMS risk-adjusted scores for specific conditions
- Lower scores typically indicate better performance
- Confidence intervals provide statistical reliability context

### Rating Measures
- CMS overall hospital star ratings (1-5 stars)
- Performance percentage calculated as (rating / 5) * 100