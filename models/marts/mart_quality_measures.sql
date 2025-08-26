{{ config(materialized='table') }}

with base_data as (
    select * from {{ ref('int_facility_visits_joined') }}
),

quality_measures_normalized as (
    -- Aggregate mortality performance counts
    select
        facility_id as facility_id,
        facility_name as facility_name,
        state as state,
        hospital_type as hospital_type,
        'Mortality' as measure_domain,
        'Overall Mortality Performance' as measure_category,
        'Mortality Measures Better Than National' as measure_name,
        num_facility_mort_measures_better as measure_value,
        num_facility_mort_measures as measure_total,
        case 
            when num_facility_mort_measures > 0 
            then round(num_facility_mort_measures_better * 100.0 / num_facility_mort_measures, 2)
            else null 
        end as performance_percentage,
        'count' as measure_type,
        null as measure_score,
        null as confidence_lower,
        null as confidence_upper
    from base_data
    where num_facility_mort_measures > 0
    
    union all
    
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        'Mortality',
        'Overall Mortality Performance',
        'Mortality Measures Worse Than National',
        num_facility_mort_measures_worse,
        num_facility_mort_measures,
        case 
            when num_facility_mort_measures > 0 
            then round(num_facility_mort_measures_worse * 100.0 / num_facility_mort_measures, 2)
            else null 
        end,
        'count',
        null, null, null
    from base_data
    where num_facility_mort_measures > 0
    
    union all
    
    -- Aggregate safety performance counts
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        'Safety',
        'Overall Safety Performance',
        'Safety Measures Better Than National',
        num_facility_safety_measures_better,
        num_facility_safety_measures,
        case 
            when num_facility_safety_measures > 0 
            then round(num_facility_safety_measures_better * 100.0 / num_facility_safety_measures, 2)
            else null 
        end,
        'count',
        null, null, null
    from base_data
    where num_facility_safety_measures > 0
    
    union all
    
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        'Safety',
        'Overall Safety Performance',
        'Safety Measures Worse Than National',
        num_facility_safety_measures_worse,
        num_facility_safety_measures,
        case 
            when num_facility_safety_measures > 0 
            then round(num_facility_safety_measures_worse * 100.0 / num_facility_safety_measures, 2)
            else null 
        end,
        'count',
        null, null, null
    from base_data
    where num_facility_safety_measures > 0
    
    union all
    
    -- Aggregate readmission performance counts  
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        'Readmission',
        'Overall Readmission Performance',
        'Readmission Measures Better Than National',
        num_facility_readm_measures_better,
        readm_group_measure_count,
        case 
            when readm_group_measure_count > 0 
            then round(num_facility_readm_measures_better * 100.0 / readm_group_measure_count, 2)
            else null 
        end,
        'count',
        null, null, null
    from base_data
    where readm_group_measure_count > 0
    
    union all
    
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        'Readmission',
        'Overall Readmission Performance',
        'Readmission Measures Worse Than National',
        num_facility_readm_measures_worse,
        readm_group_measure_count,
        case 
            when readm_group_measure_count > 0 
            then round(num_facility_readm_measures_worse * 100.0 / readm_group_measure_count, 2)
            else null 
        end,
        'count',
        null, null, null
    from base_data
    where readm_group_measure_count > 0
    
    union all
    
    -- Condition-specific readmission risk scores with confidence intervals
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        'Readmission',
        case 
            when measure_id like '%AMI%' then 'Heart Attack Readmission'
            when measure_id like '%HF%' then 'Heart Failure Readmission'
            when measure_id like '%PN%' then 'Pneumonia Readmission'
            when measure_id like '%HWR%' or measure_id like '%Hybrid%' then 'Hospital-Wide Readmission'
            else 'Other Readmission'
        end,
        measure_name,
        null, -- no count for individual measures
        null, -- no total for individual measures
        null, -- no percentage for individual measures
        'score',
        score,
        low_estimate,
        high_estimate
    from base_data
    where measure_id is not null and score is not null
    
    union all
    
    -- CMS star ratings for overall quality assessment
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        'Overall Quality',
        'Hospital Star Rating',
        'Overall Hospital Rating',
        overall_rating,
        5, -- out of 5 stars
        round(overall_rating * 100.0 / 5, 2),
        'rating',
        overall_rating,
        null, null
    from base_data
    where overall_rating is not null
),

quality_with_benchmarks as (
    select
        *,
        
        -- Performance benchmarking within same measure type with null handling
        percent_rank() over (
            partition by measure_domain, measure_name 
            order by 
                case when measure_type = 'score' and measure_score is not null then measure_score end asc,
                case when measure_type in ('count', 'rating') and performance_percentage is not null then performance_percentage end desc
        ) as performance_percentile,
        
        -- Risk-based performance classification
        case 
            when measure_type = 'score' then
                case 
                    when measure_score is null then 'Unknown'
                    when measure_score <= -10 then 'Excellent'
                    when measure_score <= -5 then 'Good' 
                    when measure_score <= 5 then 'Average'
                    when measure_score <= 10 then 'Below Average'
                    else 'Poor'
                end
            when measure_type = 'count' and measure_name like '%Better%' then
                case 
                    when performance_percentage is null then 'Unknown'
                    when performance_percentage >= 75 then 'Excellent'
                    when performance_percentage >= 50 then 'Good'
                    when performance_percentage >= 25 then 'Average'
                    else 'Poor'
                end
            when measure_type = 'count' and measure_name like '%Worse%' then
                case 
                    when performance_percentage is null then 'Unknown'
                    when performance_percentage <= 10 then 'Excellent'
                    when performance_percentage <= 25 then 'Good'
                    when performance_percentage <= 50 then 'Average'
                    else 'Poor'
                end
            when measure_type = 'rating' then
                case 
                    when measure_value is null then 'Unknown'
                    when measure_value >= 4 then 'Excellent'
                    when measure_value >= 3 then 'Good'
                    when measure_value >= 2 then 'Average'
                    else 'Poor'
                end
            else 'Unknown'
        end as performance_tier,
        
        -- Data quality and performance alerts with null safety
        case 
            when measure_type = 'score' and confidence_upper is not null and confidence_lower is not null 
                 and confidence_upper - confidence_lower > 20 then 'High Uncertainty'
            when measure_type = 'count' and measure_total is not null and measure_total < 3 then 'Low Volume'
            when measure_name like '%Worse%' and performance_percentage is not null and performance_percentage > 50 then 'Concerning Performance'
            when measure_name like '%Better%' and performance_percentage is not null and performance_percentage > 75 then 'Exemplary Performance'
            else null
        end as quality_flag
        
    from quality_measures_normalized
),

final as (
    select
        -- Core hospital identifiers
        facility_id,
        facility_name,
        state,
        hospital_type,
        
        -- Quality measure taxonomy
        measure_domain,
        measure_category,
        measure_name,
        
        -- Core performance values and ratios
        measure_value,
        measure_total,
        performance_percentage,
        measure_type,
        
        -- Risk-adjusted scores with uncertainty bounds
        measure_score,
        confidence_lower,
        confidence_upper,
        case 
            when confidence_upper is not null and confidence_lower is not null 
            then confidence_upper - confidence_lower 
            else null 
        end as confidence_interval_width,
        
        -- Comparative performance positioning
        round(performance_percentile * 100, 1) as performance_percentile_rank,
        performance_tier,
        quality_flag,
        
        -- Operational and executive alerts
        case 
            when performance_tier = 'Poor' then true
            when quality_flag = 'Concerning Performance' then true
            else false
        end as requires_attention,
        
        case 
            when performance_tier = 'Excellent' then true
            when quality_flag = 'Exemplary Performance' then true
            else false
        end as exemplary_performance,
        
        current_timestamp() as updated_at
        
    from quality_with_benchmarks
)

select * from final
order by 
    facility_name,
    measure_domain,
    measure_category,
    measure_name