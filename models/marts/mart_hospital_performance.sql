{{ config(materialized='table') }}

with base_data as (
    select * from {{ ref('int_facility_visits_joined') }}
),

hospital_aggregates as (
    select
        facility_id,
        any_value(facility_name) as facility_name,
        any_value(address) as address,
        any_value(city_town) as city_town,
        any_value(state) as state,
        any_value(zip_code) as zip_code,
        any_value(county_parish) as county_parish,
        any_value(phone_number) as phone_number,
        
        any_value(hospital_type) as hospital_type,
        any_value(hospital_ownership) as hospital_ownership,
        any_value(emergency_services) as emergency_services,
        any_value(birthday_friendly) as birthday_friendly,
        any_value(overall_rating) as overall_rating,
        any_value(overall_rating_footnote) as overall_rating_footnote,
        any_value(mort_group_measure_count) as mort_group_measure_count,
        any_value(num_facility_mort_measures) as num_facility_mort_measures,
        any_value(num_facility_mort_measures_better) as num_facility_mort_measures_better,
        any_value(num_facility_mort_measures_no_diff) as num_facility_mort_measures_no_diff,
        any_value(num_facility_mort_measures_worse) as num_facility_mort_measures_worse,
        
        any_value(safety_group_measure_count) as safety_group_measure_count,
        any_value(num_facility_safety_measures) as num_facility_safety_measures,
        any_value(num_facility_safety_measures_better) as num_facility_safety_measures_better,
        any_value(num_facility_safety_measures_no_diff) as num_facility_safety_measures_no_diff,
        any_value(num_facility_safety_measures_worse) as num_facility_safety_measures_worse,
        
        any_value(readm_group_measure_count) as readm_group_measure_count,
        any_value(num_facility_readm_measures_better) as num_facility_readm_measures_better,
        any_value(num_facility_readm_measures_no_diff) as num_facility_readm_measures_no_diff,
        any_value(num_facility_readm_measures_worse) as num_facility_readm_measures_worse,
        
        count(distinct measure_id) as total_readmission_measures,
        count(distinct case when compare_to_national like '%Better%' then measure_id end) as measures_better_than_national,
        count(distinct case when compare_to_national like '%Worse%' then measure_id end) as measures_worse_than_national,
        count(distinct case when compare_to_national like '%Average%' then measure_id end) as measures_average_national,
        
        sum(coalesce(denominator, 0)) as total_patient_volume,
        sum(coalesce(patient_num, 0)) as total_patients_measured,
        sum(coalesce(patient_return_num, 0)) as total_patient_returns,
        
        avg(score) as avg_readmission_score,
        min(score) as min_readmission_score,
        max(score) as max_readmission_score,
        stddev(score) as stddev_readmission_score,
        
        approx_quantiles(score, 4)[offset(1)] as q1_readmission_score,
        approx_quantiles(score, 4)[offset(2)] as median_readmission_score,
        approx_quantiles(score, 4)[offset(3)] as q3_readmission_score,
        count(*) as total_measures_reported,
        count(case when score is not null then 1 end) as measures_with_scores,
        count(case when patient_num is not null then 1 end) as measures_with_patient_counts
        
    from base_data
    group by facility_id
),

performance_calculations as (
    select
        *,
        
        case 
            when num_facility_mort_measures > 0 
            then round(num_facility_mort_measures_better * 100.0 / num_facility_mort_measures, 2)
            else null 
        end as mortality_performance_pct,
        
        case 
            when num_facility_safety_measures > 0 
            then round(num_facility_safety_measures_better * 100.0 / num_facility_safety_measures, 2)
            else null 
        end as safety_performance_pct,
        
        case 
            when readm_group_measure_count > 0 
            then round(num_facility_readm_measures_better * 100.0 / readm_group_measure_count, 2)
            else null 
        end as readmission_performance_pct,
        
        -- Patient return rate calculation with validation
        case 
            when total_patients_measured > 0 and total_patient_returns >= 0
            then round(total_patient_returns * 100.0 / total_patients_measured, 2)
            else null 
        end as patient_return_rate_pct,
        
        round(measures_with_scores * 100.0 / total_measures_reported, 2) as score_completeness_pct,
        round(measures_with_patient_counts * 100.0 / total_measures_reported, 2) as patient_data_completeness_pct,
        
        -- Performance classification based on CMS star ratings
        case 
            when overall_rating >= 4 then 'High Performance'
            when overall_rating >= 3 then 'Average Performance'
            when overall_rating >= 2 then 'Below Average Performance'
            when overall_rating = 1 then 'Poor Performance'
            when overall_rating is null then 'Not Rated'
            else 'Not Rated'
        end as performance_tier
        
    from hospital_aggregates
)

select
    -- Core facility identification and contact
    facility_id,
    facility_name,
    address,
    city_town as city,
    state,
    zip_code,
    county_parish as county,
    phone_number,
    
    -- Operational profile and service offerings
    hospital_type,
    hospital_ownership,
    emergency_services,
    birthday_friendly,
    
    -- CMS star rating and performance classification
    overall_rating,
    overall_rating_footnote,
    performance_tier,
    
    -- Comparative quality performance percentages
    mortality_performance_pct,
    safety_performance_pct,
    readmission_performance_pct,
    
    -- Quality measure performance breakdowns
    num_facility_mort_measures as mortality_measures_total,
    num_facility_mort_measures_better as mortality_measures_better,
    num_facility_mort_measures_worse as mortality_measures_worse,
    
    num_facility_safety_measures as safety_measures_total,
    num_facility_safety_measures_better as safety_measures_better,
    num_facility_safety_measures_worse as safety_measures_worse,
    
    readm_group_measure_count as readmission_measures_total,
    num_facility_readm_measures_better as readmission_measures_better,
    num_facility_readm_measures_worse as readmission_measures_worse,
    
    -- Patient census and outcome tracking
    total_patient_volume,
    total_patients_measured,
    total_patient_returns,
    patient_return_rate_pct,
    
    -- Risk-adjusted performance distribution
    avg_readmission_score,
    min_readmission_score,
    max_readmission_score,
    stddev_readmission_score,
    median_readmission_score,
    
    -- National benchmarking performance summary
    measures_better_than_national,
    measures_worse_than_national,
    measures_average_national,
    total_readmission_measures,
    
    -- Reporting completeness and data integrity metrics
    score_completeness_pct,
    patient_data_completeness_pct,
    total_measures_reported,
    
    -- Data freshness and lineage tracking
    current_timestamp() as updated_at
    
from performance_calculations
order by overall_rating desc, facility_name