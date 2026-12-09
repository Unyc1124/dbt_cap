-- Intermediate (Task 3): orders + order_items + products + customers.
-- Grain: one row per VALID order line.
--   line_amount  = quantity * effective unit price
--   order_amount = total of all valid lines on the same order
with lines as (

    select * from {{ ref('int_order_items_enriched') }}
    where is_valid

),

orders as (

    select
        order_id,
        customer_id,
        order_date,
        order_status
    from {{ ref('stg_orders') }}

),

customers as (

    select
        customer_id,
        first_name,
        last_name,
        city,
        state
    from {{ ref('stg_customers') }}

)

select
    l.order_item_id,
    l.order_id,
    o.customer_id,
    nullif(trim(concat_ws(' ', c.first_name, c.last_name)), '') as customer_name,
    c.city,
    c.state,
    l.product_id,
    l.product_name,
    l.category                                                  as product_category,
    o.order_date,
    o.order_status,
    l.quantity,
    l.effective_price                                           as unit_price,
    l.line_total                                                as line_amount,
    sum(l.line_total) over (partition by l.order_id)            as order_amount
from lines l
inner join orders    o on l.order_id    = o.order_id
left join  customers c on o.customer_id = c.customer_id
