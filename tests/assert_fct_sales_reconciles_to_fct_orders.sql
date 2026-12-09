-- Singular test: completed revenue in fct_sales must equal revenue in fct_orders.
-- Returns a row (= test fails) if the two differ by more than 1 paisa.
select
    s.sales_revenue,
    o.orders_revenue,
    abs(s.sales_revenue - o.orders_revenue) as difference
from (
    select coalesce(sum(line_amount), 0) as sales_revenue
    from {{ ref('fct_sales') }}
    where status = 'Completed'
) s
cross join (
    select coalesce(sum(recognized_revenue), 0) as orders_revenue
    from {{ ref('fct_orders') }}
) o
where abs(s.sales_revenue - o.orders_revenue) > 0.01
