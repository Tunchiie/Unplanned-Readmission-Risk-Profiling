{{ config(materialized='table') }}

with base_data as (
    select * from {{ ref('int_facility_visits_joined') }}
),

readmission_measures as (
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        hospital_ownership,
        
        measure_id,
        measure_name,
        compare_to_national,
        
        score as readmission_score,
        low_estimate,
        high_estimate,
        (high_estimate - low_estimate) as confidence_interval_width,
        
        denominator as total_eligible_patients,
        patient_num as patients_in_measure,
        patient_return_num as patients_returned,
        
        case 
            when patient_num > 0 
            then round(patient_return_num * 100.0 / patient_num, 2)
            else null 
        end as actual_return_rate_pct,
        
        start_date,
        end_date,
        date_diff(end_date, start_date, day) as measurement_period_days,
        -- CMS risk categorization based on standardized scores
        case 
            when score <= -10 then 'Very Low Risk'
            when score <= -5 then 'Low Risk'
            when score <= 5 then 'Average Risk'
            when score <= 10 then 'High Risk'
            when score > 10 then 'Very High Risk'
            else 'Unknown Risk'
        end as risk_category,
        
        -- Use normalized comparison from staging layer
        compare_to_national as national_comparison,
        case 
            when measure_id like '%AMI%' then 'Acute Myocardial Infarction'
            when measure_id like '%HF%' then 'Heart Failure'
            when measure_id like '%PN%' then 'Pneumonia'
            when measure_id like '%HWR%' or measure_id like '%Hybrid%' then 'Hospital-Wide'
            when measure_id like '%COPD%' then 'COPD'
            when measure_id like '%HIP%' or measure_id like '%KNEE%' then 'Orthopedic'
            else 'Other'
        end as condition_category,
        
        case 
            when (high_estimate - low_estimate) <= 5 then 'High Confidence'
            when (high_estimate - low_estimate) <= 10 then 'Medium Confidence'
            else 'Low Confidence'
        end as confidence_level
        
    from base_data
    where measure_id is not null
),

measure_rankings as (
    select 
        *,
        row_number() over (
            partition by measure_id 
            order by readmission_score asc
        ) as performance_rank_by_measure,
        
        count(*) over (partition by measure_id) as total_hospitals_for_measure,
        case 
            when count(*) over (partition by measure_id) > 1 then
                round(
                    (row_number() over (partition by measure_id order by readmission_score asc) - 1) * 100.0 
                    / (count(*) over (partition by measure_id) - 1), 
                    1
                )
            else 50.0  -- Default to median percentile for single hospital measures
        end as performance_percentile,
        
        -- Standardized comparison scoring based on normalized categories
        case 
            when compare_to_national = 'Better than National' then 1
            when compare_to_national = 'Same as National' then 0  
            when compare_to_national = 'Worse than National' then -1
            else null
        end as comparison_score
        
    from readmission_measures
),

final as (
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        hospital_ownership,
        
        measure_id,
        measure_name,
        condition_category,
        
        readmission_score,
        risk_category,
        low_estimate,
        high_estimate,
        confidence_interval_width,
        confidence_level,
        
        compare_to_national,
        compare_to_national as national_comparison,
        comparison_score,
        
        performance_rank_by_measure,
        total_hospitals_for_measure,
        performance_percentile,
        
        total_eligible_patients,
        patients_in_measure,
        patients_returned,
        actual_return_rate_pct,
        
        start_date,
        end_date,
        measurement_period_days,
        case 
            when readmission_score is null then 'Missing Score'
            when patients_in_measure < 25 then 'Low Volume'
            when confidence_interval_width > 20 then 'High Uncertainty'
            when performance_percentile <= 10 then 'Bottom Decile'
            when performance_percentile >= 90 then 'Top Decile'
            else 'Standard'
        end as quality_flag,
        
        -- Alert flag for facilities with concerning risk profiles
        case 
            when compare_to_national = 'Worse than National' and risk_category in ('High Risk', 'Very High Risk') then 'True'
            else 'False'
        end as high_risk_alert,
        
        current_timestamp() as updated_at
        
    from measure_rankings
)

select * from final
order by 
    condition_category,
    measure_id,
    performance_percentile desc,
    facility_name