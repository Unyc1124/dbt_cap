-- Mart (Task 4): customer dimension, one row per customer.
-- Segment thresholds come from the seed customer_segments (seeds/customer_segments.csv).
with customers as (

    select * from {{ ref('stg_customers') }}

),

metrics as (

    select * from {{ ref('int_customer_orders') }}

),

enriched as (

    select
        {{ generate_surrogate_key(['c.customer_id']) }}   as customer_key,
        c.customer_id,
        c.first_name,
        c.last_name,
        nullif(trim(concat_ws(' ', c.first_name, c.last_name)), '') as full_name,
        c.email,
        c.is_valid_email,
        c.signup_date,
        c.city,
        c.state,
        coalesce(m.total_orders, 0)                       as total_orders,
        coalesce(m.completed_orders, 0)                   as completed_orders,
        m.first_order_date,
        m.last_order_date,
        m.last_completed_order_date,
        coalesce(m.total_spent, 0)                        as lifetime_value,
        m.avg_order_value
    from customers c
    left join metrics m
        on c.customer_id = m.customer_id

),

segments as (

    select segment_name, min_lifetime_value
    from {{ ref('customer_segments') }}

)

select
    e.*,
    s.segment_name as customer_segment
from enriched e
left join segments s
    on e.lifetime_value >= s.min_lifetime_value
qualify row_number() over (
    partition by e.customer_id
    order by s.min_lifetime_value desc
) = 1
