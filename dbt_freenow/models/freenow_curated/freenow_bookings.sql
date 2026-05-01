{{ config(
    materialized='table',
    cluster_by=["driver_id", "booking_status"]
  ) 
}}

with bookings as (
    select 
        id as booking_id, 
        cast(request_date as date) as booking_date, 
        status as booking_status, 
        id_driver as driver_id, 
        safe_cast(estimated_route_fare as float64) as estimated_route_fare
    from {{ source('freenow_raw','freenow_bookings_raw') }}
)

select distinct
    booking_id, 
    booking_date, 
    booking_status, 
    driver_id, 
    estimated_route_fare
from bookings