select
    uv.facility_id,
    uv.facility_name,
    count(*) as readmission_records
from {{ ref('stg_unplanned_visits') }} uv
left join {{ ref('stg_hospital_info') }} hi
    on uv.facility_id = hi.facility_id
where hi.facility_id is null
group by uv.facility_id, uv.facility_name