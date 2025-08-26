select
    facility_id,
    facility_name,
    measure_id,
    readmission_score,
    low_estimate,
    high_estimate
from {{ ref('mart_readmission_risk') }}
where readmission_score < low_estimate 
   or readmission_score > high_estimate