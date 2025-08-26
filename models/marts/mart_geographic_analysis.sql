{{ config(materialized='table') }}

with base_data as (
    select * from {{ ref('int_facility_visits_joined') }}
),

state_aggregations as (
    select
        state,
        
        -- Healthcare infrastructure and market composition
        count(distinct facility_id) as total_hospitals,
        count(distinct case when emergency_services = 'Yes' then facility_id end) as hospitals_with_emergency,
        count(distinct case when hospital_ownership like '%Government%' then facility_id end) as government_hospitals,
        count(distinct case when hospital_ownership like '%Proprietary%' then facility_id end) as proprietary_hospitals,
        count(distinct case when hospital_ownership like '%non-profit%' then facility_id end) as nonprofit_hospitals,
        
        -- CMS quality rating distribution across state
        avg(overall_rating) as avg_hospital_rating,
        count(distinct case when overall_rating >= 4 then facility_id end) as high_rated_hospitals,
        count(distinct case when overall_rating <= 2 then facility_id end) as low_rated_hospitals,
        
        -- State-level patient census and care delivery
        sum(coalesce(denominator, 0)) as total_patient_volume,
        sum(coalesce(patient_num, 0)) as total_patients_measured,
        sum(coalesce(patient_return_num, 0)) as total_patient_returns,
        
        -- Regional readmission risk performance
        avg(score) as avg_readmission_score,
        stddev(score) as stddev_readmission_score,
        min(score) as best_readmission_score,
        max(score) as worst_readmission_score,
        
        -- State performance vs national benchmarks
        count(distinct case when compare_to_national like '%Better%' then facility_id end) as hospitals_better_than_national,
        count(distinct case when compare_to_national like '%Worse%' then facility_id end) as hospitals_worse_than_national,
        
        -- State-level quality domain performance averages
        avg(num_facility_mort_measures_better * 100.0 / nullif(num_facility_mort_measures, 0)) as avg_mortality_performance_pct,
        avg(num_facility_safety_measures_better * 100.0 / nullif(num_facility_safety_measures, 0)) as avg_safety_performance_pct,
        avg(num_facility_readm_measures_better * 100.0 / nullif(readm_group_measure_count, 0)) as avg_readmission_performance_pct
        
    from base_data
    group by state
),

county_aggregations as (
    select
        state,
        county_parish as county,
        
        -- County-level healthcare market analysis
        count(distinct facility_id) as county_total_hospitals,
        avg(overall_rating) as county_avg_rating,
        sum(coalesce(denominator, 0)) as county_patient_volume,
        avg(score) as county_avg_readmission_score,
        
        -- Healthcare service availability assessment
        case 
            when count(distinct case when emergency_services = 'Yes' then facility_id end) > 0 
            then 'Has Emergency Care' 
            else 'No Emergency Care' 
        end as emergency_care_access,
        
        -- Market ownership structure analysis
        case 
            when count(distinct case when hospital_ownership like '%Government%' then facility_id end) 
                 >= count(distinct facility_id) / 2 then 'Primarily Government'
            when count(distinct case when hospital_ownership like '%non-profit%' then facility_id end) 
                 >= count(distinct facility_id) / 2 then 'Primarily Non-Profit'
            when count(distinct case when hospital_ownership like '%Proprietary%' then facility_id end) 
                 >= count(distinct facility_id) / 2 then 'Primarily For-Profit'
            else 'Mixed Ownership'
        end as dominant_ownership_type,
        
        -- County quality performance classification
        case 
            when avg(overall_rating) >= 4 then 'High Performing County'
            when avg(overall_rating) >= 3 then 'Average Performing County'
            when avg(overall_rating) >= 2 then 'Below Average County'
            else 'Low Performing County'
        end as county_performance_tier
        
    from base_data
    group by state, county_parish
),

state_rankings as (
    select
        *,
        -- State competitive rankings across quality dimensions
        row_number() over (order by avg_hospital_rating desc) as state_quality_rank,
        row_number() over (order by avg_readmission_score asc) as state_readmission_rank,
        row_number() over (order by total_hospitals desc) as state_hospital_count_rank,
        row_number() over (order by total_patient_volume desc) as state_volume_rank,
        
        -- National performance percentile positioning
        percent_rank() over (order by avg_hospital_rating) as quality_percentile,
        percent_rank() over (order by avg_readmission_score desc) as readmission_percentile,
        
        -- State-level patient outcome metrics
        case 
            when total_patients_measured > 0 
            then round(total_patient_returns * 100.0 / total_patients_measured, 2)
            else null 
        end as state_return_rate_pct,
        
        -- Healthcare resource density and accessibility
        case 
            when total_patient_volume > 0 
            then round(total_hospitals * 1000.0 / total_patient_volume, 2)
            else null 
        end as hospitals_per_1k_patients
        
    from state_aggregations
),

geographic_insights as (
    select
        s.*,
        
        -- Quality-based regional market segmentation
        case 
            when s.quality_percentile >= 0.8 then 'Top Performing Region'
            when s.quality_percentile >= 0.6 then 'Above Average Region'
            when s.quality_percentile >= 0.4 then 'Average Region'
            when s.quality_percentile >= 0.2 then 'Below Average Region'
            else 'Bottom Performing Region'
        end as regional_performance_classification,
        
        -- Healthcare accessibility evaluation
        case 
            when s.hospitals_per_1k_patients >= 2.0 then 'High Access'
            when s.hospitals_per_1k_patients >= 1.0 then 'Moderate Access'
            when s.hospitals_per_1k_patients >= 0.5 then 'Limited Access'
            else 'Very Limited Access'
        end as healthcare_access_level,
        
        -- Market improvement potential assessment
        case 
            when s.hospitals_worse_than_national > s.hospitals_better_than_national 
            then 'High Improvement Opportunity'
            when s.hospitals_worse_than_national = s.hospitals_better_than_national 
            then 'Moderate Improvement Opportunity'
            else 'Low Improvement Opportunity'
        end as improvement_opportunity
        
    from state_rankings s
)

select
    -- State-level market identification
    state,
    
    -- Healthcare delivery infrastructure metrics
    total_hospitals,
    hospitals_with_emergency,
    government_hospitals,
    proprietary_hospitals,
    nonprofit_hospitals,
    hospitals_per_1k_patients,
    
    -- CMS quality performance and rankings
    round(avg_hospital_rating, 2) as avg_hospital_rating,
    high_rated_hospitals,
    low_rated_hospitals,
    state_quality_rank,
    round(quality_percentile * 100, 1) as quality_percentile_rank,
    
    -- Regional readmission risk analysis
    round(avg_readmission_score, 2) as avg_readmission_score,
    round(stddev_readmission_score, 2) as stddev_readmission_score,
    round(best_readmission_score, 2) as best_readmission_score,
    round(worst_readmission_score, 2) as worst_readmission_score,
    state_readmission_rank,
    
    -- Care delivery volume and patient outcomes
    total_patient_volume,
    total_patients_measured,
    total_patient_returns,
    state_return_rate_pct,
    
    -- State performance vs national benchmarks
    hospitals_better_than_national,
    hospitals_worse_than_national,
    round((hospitals_better_than_national * 100.0 / nullif(total_hospitals, 0)), 1) as pct_better_than_national,
    
    -- Multi-domain quality performance averages
    round(avg_mortality_performance_pct, 1) as avg_mortality_performance_pct,
    round(avg_safety_performance_pct, 1) as avg_safety_performance_pct,
    round(avg_readmission_performance_pct, 1) as avg_readmission_performance_pct,
    
    -- Market strategy and positioning insights
    regional_performance_classification,
    healthcare_access_level,
    improvement_opportunity,
    
    -- Competitive state rankings
    state_hospital_count_rank,
    state_volume_rank,
    
    current_timestamp() as updated_at
    
from geographic_insights
order by state_quality_rank, state

-- Add county-level summary as union (optional - can be separate mart)
-- union all
-- select county details...