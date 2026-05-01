{{ config(
    materialized='table',
    cluster_by=["driver_id", "country"]
  ) 
}}

with drivers as (
    select 
        id as driver_id, 
        case 
            when country in ('AT', 'AUSTRIA', 'Österreich') 
                then 'Austria'
            when country in ('FRANCE', 'FR') 
                then 'France'
        else country
        end as country, 
        round(safe_cast(rating as float64), 2) as driver_rating, 
        safe_cast(rating_count as int64) as rating_count, 
        date(
            case
            when regexp_contains(date_registration, r'^[0-9]+$')
                then timestamp_seconds(CAST(date_registration as int64))
            else safe_cast(date_registration as timestamp)
            end
        ) as date_registration, 
        receive_marketing
    from {{ source('freenow_raw','freenow_drivers_raw') }}
)

select distinct
    driver_id, 
    country, 
    driver_rating, 
    rating_count, 
    date_registration, 
    receive_marketing
from drivers