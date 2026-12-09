-- Intermediate: one row per order with customer, item totals and payment info.
--
-- Business rules (document these):
--   * order_total      = sum of VALID order lines (quantity * effective price)
--   * recognized_revenue = order_total for Completed orders, 0 for Returned,
--                          Cancelled and Unknown
--   * payment_status   compares total paid with order_total
with orders as (

    select * from {{ ref('stg_orders') }}

),

customers as (

    select customer_id, signup_date from {{ ref('stg_customers') }}

),

order_totals as (

    select
        order_id,
        sum(line_total)  as order_total,
        sum(quantity)    as total_units,
        count(*)         as valid_line_count
    from {{ ref('int_order_items_enriched') }}
    where is_valid
    group by order_id

),

payments as (

    select
        order_id,
        sum(payment_amount)                  as paid_amount,
        count(*)                             as payment_count,
        min(payment_date)                    as first_payment_date,
        min_by(payment_method, payment_date) as payment_method
    from {{ ref('stg_payments') }}
    group by order_id

),

joined as (

    select
        o.order_id,
        o.customer_id,
        o.order_date,
        o.order_status                                                as status,

        -- customer checks
        (o.customer_id is null)                                       as is_missing_customer,
        (o.customer_id is not null and c.customer_id is null)         as is_orphan_customer,
        coalesce(o.order_date < c.signup_date, false)                 as is_order_before_signup,

        -- order amounts
        coalesce(t.order_total, 0)                                    as order_total,
        coalesce(t.total_units, 0)                                    as total_units,
        coalesce(t.valid_line_count, 0)                               as valid_line_count,
        case when o.order_status = 'Completed'
             then coalesce(t.order_total, 0) else 0 end               as recognized_revenue,

        -- payment info
        p.payment_method,
        p.paid_amount,
        coalesce(p.payment_count, 0)                                  as payment_count,
        p.first_payment_date,
        coalesce(p.first_payment_date < o.order_date, false)          as is_payment_before_order,
        case
            when p.order_id is null                         then 'NO_PAYMENT'
            when p.paid_amount is null                      then 'AMOUNT_MISSING'
            when p.paid_amount =  coalesce(t.order_total,0) then 'MATCHED'
            when p.paid_amount = -coalesce(t.order_total,0) then 'REFUNDED'
            else 'MISMATCH'
        end                                                           as payment_status
    from orders o
    left join customers    c on o.customer_id = c.customer_id
    left join order_totals t on o.order_id    = t.order_id
    left join payments     p on o.order_id    = p.order_id

)

select * from joined
