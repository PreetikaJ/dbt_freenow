{{ config(materialized='ephemeral') }}

with offers_metrics as (
    select
        driver_id,
        route_distance,
        date(creation_timestamp) as creation_date,
        count(*) as offers_received,
        countif(offer_state = 'ACCEPTED') as offers_accepted,
        countif(driver_read_receipt = TRUE) as offers_read,
        round(avg(route_distance), 2) as avg_route_distance
    from {{ source('freenow_curated','freenow_offers') }}
    where date(creation_timestamp) between date '2021-06-01' and date '2021-06-14'
    group by 1,2,3
)

select 
    driver_id,
    creation_date,
    offers_received,
    offers_accepted,
    offers_read,
    avg_route_distance,
    round((max(route_distance) over (partition by driver_id)) ,2) as max_route_distance
from offers_metrics