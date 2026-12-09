-- Task 5, Sales KPIs: Monthly Revenue with month-over-month growth.
with monthly as (

    select
        date_trunc('month', order_date)                 as order_month,
        count_if(status = 'Completed')                  as completed_orders,
        sum(recognized_revenue)                         as revenue
    from {{ ref('fct_orders') }}
    where order_date is not null
    group by 1

),

with_prev as (

    select
        *,
        lag(revenue) over (order by order_month)        as prev_month_revenue
    from monthly

)

select
    order_month,
    completed_orders,
    revenue,
    {{ format_currency('revenue') }}                    as revenue_display,
    round(revenue / nullif(completed_orders, 0), 2)     as average_order_value,
    prev_month_revenue,
    round((revenue - prev_month_revenue) * 100.0
          / nullif(prev_month_revenue, 0), 2)           as mom_growth_pct
from with_prev
order by order_month
