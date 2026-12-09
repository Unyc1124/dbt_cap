-- Task 5, Product KPIs: Category Growth % (month over month, Completed orders).
-- growth_pct is NULL for a category's first month.
with monthly as (

    select
        product_category                                as category,
        date_trunc('month', order_date)                 as order_month,
        sum(line_amount)                                as revenue
    from {{ ref('fct_sales') }}
    where status = 'Completed'
      and order_date is not null
    group by 1, 2

),

with_prev as (

    select
        *,
        lag(revenue) over (partition by category order by order_month) as prev_month_revenue
    from monthly

)

select
    category,
    order_month,
    revenue,
    prev_month_revenue,
    round((revenue - prev_month_revenue) * 100.0
          / nullif(prev_month_revenue, 0), 2)           as growth_pct
from with_prev
order by category, order_month
