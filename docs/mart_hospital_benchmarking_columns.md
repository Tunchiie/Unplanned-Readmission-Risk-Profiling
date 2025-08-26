# Hospital Benchmarking Mart - Column Documentation

This document describes all columns in the `mart_hospital_benchmarking` data mart.

## Hospital Profile & Market Context
- **facility_id**: Unique identifier for the hospital facility
- **facility_name**: Full name of the hospital
- **state**: State where the hospital is located
- **hospital_type**: Type of hospital (e.g., Acute Care, Critical Access)
- **hospital_ownership**: Ownership structure (Government, Non-profit, Proprietary)

## Competitive Peer Group Segmentation
- **peer_group**: Comprehensive peer group classification combining hospital type, ownership, and volume tier
- **peer_group_size**: Number of hospitals in the same peer group
- **volume_tier**: Volume-based market segmentation:
  - Large Volume (≥10,000 patients)
  - Medium Volume (≥5,000 patients)
  - Small Volume (≥1,000 patients)  
  - Very Small Volume (<1,000 patients)
- **state_tier**: Regional market classification:
  - Large State (CA, TX, FL, NY, PA)
  - Medium State (IL, OH, GA, NC, MI, NJ, VA, WA, AZ, MA)
  - Small State (all others)

## Current Performance Metrics
- **overall_rating**: Hospital's current CMS overall star rating
- **avg_readmission_score**: Hospital's average risk-adjusted readmission score
- **mortality_performance_pct**: Percentage of mortality measures better than national
- **safety_performance_pct**: Percentage of safety measures better than national
- **readmission_performance_pct**: Percentage of readmission measures better than national
- **total_patient_volume**: Hospital's total patient volume

## Peer Group Performance Standards
- **peer_avg_rating**: Average CMS rating within peer group
- **peer_avg_readmission_score**: Average readmission score within peer group
- **peer_avg_mortality_pct**: Average mortality performance percentage within peer group
- **peer_avg_safety_pct**: Average safety performance percentage within peer group

## Competitive Gap Analysis vs Peer Group
- **rating_vs_peer_diff**: Difference in CMS rating compared to peer average
- **readmission_score_vs_peer_diff**: Difference in readmission score compared to peer average
- **mortality_vs_peer_diff**: Difference in mortality performance compared to peer average
- **safety_vs_peer_diff**: Difference in safety performance compared to peer average

## Peer Group Competitive Positioning
- **peer_rank_by_rating**: Hospital's rank within peer group by CMS rating (1 = best)
- **peer_rank_by_readmission**: Hospital's rank within peer group by readmission score (1 = best)
- **peer_performance_quartile**: Performance quartile within peer group:
  - Top Quartile (≥75th percentile)
  - Second Quartile (≥50th percentile)
  - Third Quartile (≥25th percentile)
  - Bottom Quartile (<25th percentile)
- **peer_rating_percentile_rank**: Percentile rank (0-100) for CMS rating within peer group
- **peer_readmission_percentile_rank**: Percentile rank (0-100) for readmission performance within peer group

## Market Positioning Assessment
- **quality_competitive_position**: Overall quality position vs peers:
  - Significant Quality Advantage (≥1.0 rating difference)
  - Moderate Quality Advantage (≥0.5 rating difference)
  - Comparable Quality (-0.5 to 0.5 rating difference)
  - Moderate Quality Disadvantage (≤-0.5 rating difference)
  - Significant Quality Disadvantage (≤-1.0 rating difference)
- **readmission_competitive_position**: Readmission performance vs peers:
  - Significantly Better Readmission Performance (≤-5.0 score difference)
  - Better Readmission Performance (≤-2.0 score difference)
  - Average Readmission Performance (-2.0 to 2.0 score difference)
  - Worse Readmission Performance (≥2.0 score difference)
  - Significantly Worse Readmission Performance (≥5.0 score difference)
- **composite_competitive_score**: Weighted performance index (0-100):
  - CMS Rating: 40% weight
  - Readmission Performance: 30% weight
  - Mortality Performance: 15% weight
  - Safety Performance: 15% weight

## Strategic Insights
- **improvement_opportunities**: Array of performance areas needing improvement:
  - Mortality Performance (when >10% below peer average)
  - Safety Performance (when >10% below peer average)
  - Readmission Performance (when >10% below peer average)
  - Overall Quality Rating (when >0.5 stars below peer average)
- **competitive_strengths**: Array of performance areas where hospital excels:
  - Mortality Performance (when >10% above peer average)
  - Safety Performance (when >10% above peer average)
  - Readmission Performance (when >10% above peer average)
  - Overall Quality Rating (when >0.5 stars above peer average)

## Market Position Classification
- **market_position**: Strategic market position based on composite score:
  - Market Leader (≥80 composite score)
  - Strong Competitor (≥60 composite score)
  - Average Performer (≥40 composite score)
  - Below Average Performer (≥20 composite score)
  - Needs Significant Improvement (<20 composite score)

## System Fields
- **updated_at**: Timestamp when the record was last updated

## Benchmarking Use Cases
This mart supports:
- Competitive positioning analysis
- Peer group performance comparison
- Strategic planning and goal setting
- Market share and positioning strategies
- Performance improvement prioritization
- Executive dashboards and scorecards