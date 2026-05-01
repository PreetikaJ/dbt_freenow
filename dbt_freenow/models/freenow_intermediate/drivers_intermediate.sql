{{ config(materialized='ephemeral') }}

with generate_date as (
    select 
        gen_date as driver_activity_date
    from unnest(generate_date_array(date '2021-06-01', date '2021-06-14')) as gen_date
),

generate_driver_data AS (
  select
      driver.driver_id,
      driver.date_registration,
      driver.country, 
      driver.driver_rating, 
      driver.rating_count, 
      driver.receive_marketing,
      gd.driver_activity_date,
      date_diff(gd.driver_activity_date, driver.date_registration, day) as driver_tenure_period
  from {{ source('freenow_curated','freenow_drivers') }} as driver
  cross join generate_date as gd
)

select 
    driver_id,
    date_registration,
    country, 
    driver_rating, 
    rating_count, 
    receive_marketing,
    driver_activity_date,
    max(driver_tenure_period) over (partition by driver_id) as driver_tenure_period
from generate_driver_data
where date_registration <= date '2021-06-14'