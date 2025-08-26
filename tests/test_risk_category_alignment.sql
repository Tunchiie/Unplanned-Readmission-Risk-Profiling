select
    facility_id,
    facility_name,
    measure_id,
    readmission_score,
    risk_category,
    case 
        when readmission_score <= -10 and risk_category != 'Very Low Risk' then 'Very Low Risk misalignment'
        when readmission_score > -10 and readmission_score <= -5 and risk_category != 'Low Risk' then 'Low Risk misalignment'
        when readmission_score > -5 and readmission_score <= 5 and risk_category != 'Average Risk' then 'Average Risk misalignment'
        when readmission_score > 5 and readmission_score <= 10 and risk_category != 'High Risk' then 'High Risk misalignment'
        when readmission_score > 10 and risk_category != 'Very High Risk' then 'Very High Risk misalignment'
        else null
    end as risk_misalignment
from {{ ref('mart_readmission_risk') }}
where readmission_score is not null