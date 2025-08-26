{{ config(materialized='table') }}

select
    facilityId as facility_id,
    facilityName as facility_name,
    address,
    cityTown as city_town,
    state,
    zipCode as zip_code,
    countyParish as county_parish,
    phoneNumber as phone_number,
    
    hospitalType as hospital_type,
    -- Normalize ownership categories to consistent format
    case 
        when lower(hospitalOwnership) like '%government%' then 'Government'
        when lower(hospitalOwnership) like '%proprietary%' then 'For-Profit'
        when lower(hospitalOwnership) like '%voluntary%' or lower(hospitalOwnership) like '%non-profit%' then 'Non-Profit'
        when lower(hospitalOwnership) like '%physician%' then 'Physician Owned'
        else hospitalOwnership
    end as hospital_ownership,
    -- Normalize boolean values to consistent True/False format
    case 
        when lower(emergencyServices) in ('yes', 'true', '1') then 'True'
        when lower(emergencyServices) in ('no', 'false', '0') then 'False'
        else null
    end as emergency_services,
    
    case 
        when lower(birthdayFriendly) in ('yes', 'true', '1') then 'True'
        when lower(birthdayFriendly) in ('no', 'false', '0') then 'False'
        else null
    end as birthday_friendly,
    
    safe_cast(overallRating as int64) as overall_rating,
    overallRatingfootnote as overall_rating_footnote,
    
    safe_cast(MORTGroupMeasureCount as int64) as mort_group_measure_count,
    safe_cast(numFacilityMORTMeasures as int64) as num_facility_mort_measures,
    safe_cast(numFacilityMORTMeasuresBetter as int64) as num_facility_mort_measures_better,
    safe_cast(numFacilityMORTMeasuresNoDiff as int64) as num_facility_mort_measures_no_diff,
    safe_cast(numFacilityMORTMeasuresWorse as int64) as num_facility_mort_measures_worse,
    
    safe_cast(SafetyGroupMeasureCount as int64) as safety_group_measure_count,
    safe_cast(numFacilitySafetyMeasures as int64) as num_facility_safety_measures,
    safe_cast(numFacilitySafetyMeasuresBetter as int64) as num_facility_safety_measures_better,
    safe_cast(numFacilitySafetyMeasuresNoDiff as int64) as num_facility_safety_measures_no_diff,
    safe_cast(numFacilitySafetyMeasuresWorse as int64) as num_facility_safety_measures_worse,
    
    READM_Group_Measure_Count as readm_group_measure_count_text,
    safe_cast(READMGroupMeasureCount as int64) as readm_group_measure_count,
    safe_cast(numFacilityREADMMeasuresBetter as int64) as num_facility_readm_measures_better,
    safe_cast(numFacilityREADMMeasuresNoDiff as int64) as num_facility_readm_measures_no_diff,
    safe_cast(numFacilityREADMMeasuresWorse as int64) as num_facility_readm_measures_worse

from {{ source('hospital_info', 'hospital_info') }}