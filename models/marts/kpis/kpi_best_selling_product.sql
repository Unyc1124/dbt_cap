-- Task 5, Product KPIs: Best Selling Product = most units sold (Completed orders).
-- Ties return more than one row.
select
    product_id,
    product_name,
    category,
    units_sold,
    revenue,
    revenue_display
from {{ ref('kpi_product_revenue') }}
where units_rank = 1
