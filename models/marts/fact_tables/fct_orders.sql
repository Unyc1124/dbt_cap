-- Mart (Task 4): order fact, one row per order (grain = order_id).
-- Data-quality flags are kept so BI users can filter them out.
select
    {{ generate_surrogate_key(['order_id']) }}                      as order_key,
    order_id,
    case when customer_id is null then null
         else {{ generate_surrogate_key(['customer_id']) }} end     as customer_key,
    to_number(to_char(order_date, 'YYYYMMDD'))                      as date_key,
    customer_id,
    order_date,
    status,
    order_total,
    recognized_revenue,
    total_units,
    payment_method,
    paid_amount,
    payment_status,
    is_orphan_customer,
    is_missing_customer,
    is_order_before_signup,
    is_payment_before_order
from {{ ref('int_orders_enriched') }}
