-- Task 5, Sales KPIs: Revenue and Average Order Value (one summary row).
-- Revenue = Completed orders only (see README business rules).
select
    sum(recognized_revenue)                                         as total_revenue,
    {{ format_currency('sum(recognized_revenue)') }}                as total_revenue_display,
    count_if(status = 'Completed')                                  as completed_orders,
    round(sum(recognized_revenue)
          / nullif(count_if(status = 'Completed'), 0), 2)           as average_order_value,
    sum(case when status = 'Completed' then total_units else 0 end) as units_sold,
    count_if(status = 'Returned')                                   as returned_orders,
    count_if(status = 'Cancelled')                                  as cancelled_orders,
    round(count_if(status = 'Returned') * 100.0 / count(*), 2)      as return_rate_pct
from {{ ref('fct_orders') }}
