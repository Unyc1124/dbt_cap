-- Intermediate (Task 3): per-customer order metrics.
-- Only customers that exist in stg_customers (orphans excluded).
--   total_orders    = all orders placed (any status)
--   total_spent     = recognised revenue (Completed orders only)
--   avg_order_value = total_spent / completed orders
select
    customer_id,
    count(*)                                                       as total_orders,
    count_if(status = 'Completed')                                 as completed_orders,
    count_if(status = 'Returned')                                  as returned_orders,
    count_if(status = 'Cancelled')                                 as cancelled_orders,
    min(order_date)                                                as first_order_date,
    max(order_date)                                                as last_order_date,
    max(case when status = 'Completed' then order_date end)        as last_completed_order_date,
    sum(recognized_revenue)                                        as total_spent,
    round(sum(recognized_revenue)
          / nullif(count_if(status = 'Completed'), 0), 2)          as avg_order_value
from {{ ref('int_orders_enriched') }}
where customer_id is not null
  and not is_orphan_customer
group by customer_id
