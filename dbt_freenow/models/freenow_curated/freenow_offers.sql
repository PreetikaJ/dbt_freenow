{{ config(
    materialized='table',
    cluster_by=["booking_id", "driver_id", "offer_state"]
  ) 
}}

with offers as (
    select 
        id as offer_id, 
        datecreated as creation_timestamp, 
        bookingid as booking_id, 
        driverid as driver_id, 
        routedistance as route_distance, 
        state as offer_state, 
        driverread as driver_read_receipt
    from {{ source('freenow_raw','freenow_offers_raw') }}
)

select distinct
    offer_id, 
    creation_timestamp, 
    booking_id, 
    driver_id, 
    route_distance, 
    offer_state, 
    driver_read_receipt
from offers