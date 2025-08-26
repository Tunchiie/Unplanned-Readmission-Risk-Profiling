select
    facility_id,
    facility_name,
    measure_id,
    start_date,
    end_date,
    measurement_period_days,
    case 
        when start_date > end_date then 'Start date after end date'
        when measurement_period_days <= 0 then 'Invalid measurement period length'
        when measurement_period_days > 400 then 'Measurement period too long'
        when start_date < '2010-01-01' then 'Start date too early'
        when end_date > current_date() then 'End date in future'
        else null
    end as period_issue
from {{ ref('mart_readmission_risk') }}
where start_date is not null and end_date is not null