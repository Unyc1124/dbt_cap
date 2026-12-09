-- Mart (Task 4): sales fact, one row per valid order line (grain = order_item_id).
-- Star schema:
--        dim_customers
--             |
--   dim_products --- fct_sales --- dim_date
select
    {{ generate_surrogate_key(['order_item_id']) }}                 as sales_key,
    order_item_id,
    order_id,
    case when customer_id is null then null
         else {{ generate_surrogate_key(['customer_id']) }} end     as customer_key,
    {{ generate_surrogate_key(['product_id']) }}                    as product_key,
    to_number(to_char(order_date, 'YYYYMMDD'))                      as date_key,
    customer_id,
    product_id,
    product_category,
    order_date,
    order_status                                                    as status,
    quantity,
    unit_price,
    line_amount,
    order_amount
from {{ ref('int_order_details') }}
