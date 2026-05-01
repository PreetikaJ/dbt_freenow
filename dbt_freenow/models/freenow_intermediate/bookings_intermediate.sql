{{ config(materialized='ephemeral') }}

with bookings_metrics as (
    select
        driver_id,
        booking_date,
        countif(booking_status = 'SUCCESS') as booking_successful,
        count(*) AS bookings_count,
        round(sum(estimated_route_fare), 2) as total_estimated_route_fare,
        countif(booking_status = 'SUCCESS' and estimated_route_fare is not null) as revenue_generated_bookings,
        round(sum(if(booking_status = 'SUCCESS', estimated_route_fare, null)), 2) as revenue_generated
    from {{ source('freenow_curated','freenow_bookings') }}
    where booking_date between date '2021-06-01' and date '2021-06-14'
    group by 1,2
)

select * from bookings_metrics