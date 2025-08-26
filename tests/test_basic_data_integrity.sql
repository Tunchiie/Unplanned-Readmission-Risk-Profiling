with staging_counts as (
    select 
        'stg_unplanned_visits' as table_name,
        count(*) as record_count
    from {{ ref('stg_unplanned_visits') }}
    
    union all
    
    select 
        'stg_hospital_info' as table_name,
        count(*) as record_count
    from {{ ref('stg_hospital_info') }}
)

select 
    table_name,
    record_count
from staging_counts
where record_count = 0  -- Fail if any core table is empty