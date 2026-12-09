-- Task 5, Sales and Product KPIs: Product Revenue (Completed orders only).
select
    p.product_id,
    p.product_name,
    p.category,
    sum(s.quantity)                                     as units_sold,
    sum(s.line_amount)                                  as revenue,
    {{ format_currency('sum(s.line_amount)') }}         as revenue_display,
    rank() over (order by sum(s.line_amount) desc)      as revenue_rank,
    rank() over (order by sum(s.quantity) desc)         as units_rank
from {{ ref('fct_sales') }} s
inner join {{ ref('dim_products') }} p
    on s.product_key = p.product_key
where s.status = 'Completed'
group by p.product_id, p.product_name, p.category
