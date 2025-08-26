with data_completeness as (
    select
        'stg_unplanned_visits' as table_name,
        count(*) as total_records,
        sum(case when facility_id is null then 1 else 0 end) as missing_facility_id,
        sum(case when measure_id is null then 1 else 0 end) as missing_measure_id,
        sum(case when score is null then 1 else 0 end) as missing_score,
        sum(case when start_date is null then 1 else 0 end) as missing_start_date
    from {{ ref('stg_unplanned_visits') }}
),

completeness_check as (
    select
        *,
        (missing_facility_id * 100.0 / total_records) as pct_missing_facility_id,
        (missing_measure_id * 100.0 / total_records) as pct_missing_measure_id,
        (missing_score * 100.0 / total_records) as pct_missing_score,
        (missing_start_date * 100.0 / total_records) as pct_missing_start_date
    from data_completeness
)

select *
from completeness_check
where pct_missing_facility_id > 1.0  -- Allow max 1% missing critical fields
   or pct_missing_measure_id > 1.0
   or pct_missing_score > 5.0        -- Allow max 5% missing scores
   or pct_missing_start_date > 1.0