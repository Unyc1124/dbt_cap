-- Task 5, Customer Lifetime Value: one row per customer with at least one completed order.
select
    customer_id,
    full_name,
    city,
    state,
    customer_segment,
    completed_orders,
    avg_order_value,
    lifetime_value,
    {{ format_currency('lifetime_value') }}               as lifetime_value_display,
    rank() over (order by lifetime_value desc)            as ltv_rank
from {{ ref('dim_customers') }}
where completed_orders > 0
