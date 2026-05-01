{{ config(
    materialized='table',
    cluster_by=["driver_id"]
) }}

with drivers_metrics as (
    select * from {{ ref('drivers_intermediate') }}
),

bookings_metrics as (
    select * from {{ ref('bookings_intermediate') }}
),

offers_metrics as (
    select * from {{ ref('offers_intermediate') }}
),

driver_activity_enhanced as (
    select
        dm.driver_id,
        dm.date_registration,
        dm.country, 
        dm.driver_rating, 
        dm.rating_count, 
        dm.receive_marketing,
        dm.driver_activity_date,
        format_date("%A", dm.driver_activity_date) as day_of_week,
        bm.booking_successful,
        bm.bookings_count,
        bm.total_estimated_route_fare,
        bm.revenue_generated_bookings,
        bm.revenue_generated,
        om.offers_received,
        om.offers_accepted,
        om.offers_read,
        om.avg_route_distance,
        om.max_route_distance,
        safe_divide(om.offers_accepted, om.offers_received) as acceptance_rate,
        safe_divide(bm.booking_successful, om.offers_accepted) as booking_conversion_rate,
        safe_divide(om.offers_read, om.offers_received) as offer_read_rate,
        case 
            when driver_tenure_period  <= 90 then 'New Driver'
            when driver_tenure_period  > 90 then 'Experienced Driver'
        else 'Invalid'
        end as driver_status,
        case 
            when driver_rating <= 1.50 then 'Inefficient'
            when driver_rating <= 4.0 then 'Efficient'
            when driver_rating <= 5.0 then 'Exceptional'
        else 'Invalid'
        end as driver_performance
    from drivers_metrics as dm
    left join bookings_metrics as bm
        on dm.driver_id = bm.driver_id
            and dm.driver_activity_date = bm.booking_date
    left join offers_metrics as om
        on dm.driver_id = om.driver_id
            and dm.driver_activity_date = om.creation_date
)

select
    driver_id,
    date_registration as driver_registration_date,
    country, 
    driver_rating, 
    rating_count, 
    receive_marketing,
    driver_activity_date,
    day_of_week,
    driver_status,
    driver_performance,
    coalesce(max_route_distance,0) as max_route_distance,
    coalesce(sum(booking_successful),0) as total_success_bookings,
    coalesce(sum(bookings_count),0) as total_bookings_generated,
    coalesce(sum(offers_received),0) as total_offers_received,
    coalesce(sum(offers_accepted),0) as total_offers_accepted,
    coalesce(sum(offers_read),0) as total_offers_read,
    coalesce(sum(revenue_generated_bookings),0) as total_success_bookings_generated_rev,
    coalesce(round(sum(total_estimated_route_fare),2),0) as total_estimated_revenue,    
    coalesce(round(sum(revenue_generated),2),0) as total_revenue_generated,    
    coalesce(round(avg(avg_route_distance),2),0) as avg_route_distance,        
    coalesce(round(avg(acceptance_rate),2),0) as acceptance_rate,
    coalesce(round(avg(booking_conversion_rate),2),0) as booking_conversion_rate,
    coalesce(round(avg(offer_read_rate),2),0) as offer_read_rate       
from driver_activity_enhanced
group by 
    driver_id,
    date_registration,
    country, 
    driver_rating, 
    rating_count, 
    receive_marketing,
    driver_activity_date,
    day_of_week,
    driver_status,
    driver_performance
