-- Task 5, Product KPIs: Category Revenue and share of total (Completed orders).
select
    product_category                                    as category,
    sum(quantity)                                       as units_sold,
    sum(line_amount)                                    as revenue,
    {{ format_currency('sum(line_amount)') }}           as revenue_display,
    round(ratio_to_report(sum(line_amount)) over () * 100, 2) as revenue_share_pct
from {{ ref('fct_sales') }}
where status = 'Completed'
group by product_category
order by revenue desc
