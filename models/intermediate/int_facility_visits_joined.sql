{{ config(materialized='view') }}

with hospital_info as (
    select * from {{ ref('stg_hospital_info') }}
),

unplanned_visits as (
    select * from {{ ref('stg_unplanned_visits') }}
)

-- Join hospital information with visit data, maintaining data quality from staging
select 
    {{ dbt_utils.star(from=ref('stg_hospital_info'), relation_alias='h') }},
    
    {{ dbt_utils.star(from=ref('stg_unplanned_visits'), relation_alias='v', 
       except=['facility_id', 'facility_name', 'address', 'city_town', 'state', 'zip_code', 'county_parish', 'phone_number']) }}

from hospital_info h
inner join unplanned_visits v
    on h.facility_id = v.facility_id
    -- Only include records with valid measurement data
    and v.measure_id is not null