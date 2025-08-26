select
    facility_id,
    facility_name,
    measure_id,
    patients_in_measure,
    patients_returned,
    (patients_returned - patients_in_measure) as excess_returns
from {{ ref('mart_readmission_risk') }}
where patients_returned > patients_in_measure
  and patients_in_measure is not null
  and patients_returned is not null