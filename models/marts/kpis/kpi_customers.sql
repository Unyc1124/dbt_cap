-- Task 5, Customer KPIs: one summary row.
--   active customer = completed order within the last N days of the data
--                     (N = var active_window_days, measured from the latest order date in the data,
--                      so the result does not drift with today's date)
--   repeat customer = 2 or more completed orders
with as_of as (

    select max(order_date) as data_as_of_date
    from {{ ref('fct_orders') }}

)

select
    count(*)                                                        as total_customers,
    count_if(c.last_completed_order_date >=
             dateadd(day, -{{ var('active_window_days') }}, a.data_as_of_date))
                                                                    as active_customers,
    count_if(c.completed_orders >= 2)                               as repeat_customers,
    round(count_if(c.completed_orders >= 2) * 100.0
          / nullif(count_if(c.completed_orders >= 1), 0), 2)        as repeat_customer_rate_pct,
    round(avg(c.lifetime_value), 2)                                 as avg_customer_lifetime_value,
    max(a.data_as_of_date)                                          as data_as_of_date
from {{ ref('dim_customers') }} c
cross join as_of a
