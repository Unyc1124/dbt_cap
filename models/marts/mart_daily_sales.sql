-- Mart: daily sales report (grain = order_date).
select
    order_date,
    count(*)                                   as total_orders,
    count_if(status = 'Completed')             as completed_orders,
    count_if(status = 'Returned')              as returned_orders,
    count_if(status = 'Cancelled')             as cancelled_orders,
    sum(recognized_revenue)                    as revenue,
    round(sum(recognized_revenue)
          / nullif(count_if(status = 'Completed'), 0), 2) as avg_order_value,
    round(count_if(status = 'Returned') * 100.0 / count(*), 2) as return_rate_pct
from {{ ref('fct_orders') }}
where order_date is not null
group by order_date
order by order_date
