select
    facility_id,
    facility_name,
    measure_id,
    national_comparison,
    risk_category,
    high_risk_alert,
    case 
        when high_risk_alert = 'True' 
             and (national_comparison != 'Worse than National' 
                  or risk_category not in ('High Risk', 'Very High Risk'))
        then 'Inappropriate high-risk alert'
        
        when high_risk_alert = 'False' 
             and national_comparison = 'Worse than National' 
             and risk_category in ('High Risk', 'Very High Risk')
        then 'Missing high-risk alert'
        
        else null
    end as alert_issue
from {{ ref('mart_readmission_risk') }}
where high_risk_alert is not null