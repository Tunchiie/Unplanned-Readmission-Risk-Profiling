{{ config(materialized='table') }}

with base as (
    select
        facilityId as facility_id,
        facilityName as facility_name,
        address,
        cityTown as city_town,
        state,
        zipCode as zip_code,
        CountyParish as county_parish,
        phoneNumber as phone_number,
        
        measureId as measure_id,
        measureName as measure_name,
        
        -- Normalize comparison categories to consistent format
        case 
            when lower(compareToNational) like '%better%' or lower(compareToNational) like '%fewer%' then 'Better than National'
            when lower(compareToNational) like '%worse%' or lower(compareToNational) like '%more%' then 'Worse than National'
            when lower(compareToNational) like '%average%' or lower(compareToNational) like '%no different%' or lower(compareToNational) like '%same%' then 'Same as National'
            else 'Unknown'
        end as compare_to_national,
        footnote,
        
        safe_cast(denominator as int64) as denominator,
        safe_cast(score as float64) as score,
        safe_cast(lowEstimate as float64) as low_estimate,
        safe_cast(highEstimate as float64) as high_estimate,
        
        -- Handle patient counts with proper null values for non-applicable cases
        case 
            when patientNum in ('Not Applicable', 'N/A', '', 'NULL') then null
            when safe_cast(patientNum as int64) < 0 then null
            else safe_cast(patientNum as int64)
        end as patient_num,
        
        case 
            when patientReturnNum in ('Not Applicable', 'N/A', '', 'NULL') then null
            when safe_cast(patientReturnNum as int64) < 0 then null
            else safe_cast(patientReturnNum as int64) 
        end as patient_return_num,
        
        safe.parse_date('%m/%d/%Y', startDate) as start_date,
        safe.parse_date('%m/%d/%Y', endDate) as end_date,
        
        -- Deduplicate on facility/period, prioritizing higher risk scores
        row_number() over (
            partition by facilityId, startDate, endDate
            order by score desc
        ) as rn

    from {{ source('unplanned_visits', 'unplanned_visits') }}
)

select * from base
where rn = 1
