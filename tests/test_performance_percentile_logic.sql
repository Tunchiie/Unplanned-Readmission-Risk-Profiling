with percentile_check as (
    select
        facility_id,
        facility_name,
        measure_id,
        performance_rank_by_measure,
        total_hospitals_for_measure,
        performance_percentile,
        case 
            when performance_rank_by_measure = 1 and performance_percentile < 90 then 'Top performer with low percentile'
            when performance_rank_by_measure = total_hospitals_for_measure and performance_percentile > 10 then 'Bottom performer with high percentile'
            when performance_percentile < 0 or performance_percentile > 100 then 'Invalid percentile range'
            else null
        end as percentile_issue
    from {{ ref('mart_readmission_risk') }}
    where total_hospitals_for_measure > 10  -- Only check measures with sufficient sample size
)

select *
from percentile_check
where percentile_issue is not null