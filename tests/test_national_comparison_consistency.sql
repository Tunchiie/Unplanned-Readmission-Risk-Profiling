select
    facility_id,
    facility_name,
    measure_id,
    national_comparison,
    comparison_score,
    case 
        when national_comparison = 'Better than National' and comparison_score != 1 then 'Better than National should have score = 1'
        when national_comparison = 'Same as National' and comparison_score != 0 then 'Same as National should have score = 0'
        when national_comparison = 'Worse than National' and comparison_score != -1 then 'Worse than National should have score = -1'
        when national_comparison = 'Unknown' and comparison_score is not null then 'Unknown should have null score'
        else null
    end as comparison_inconsistency
from {{ ref('mart_readmission_risk') }}
where national_comparison is not null