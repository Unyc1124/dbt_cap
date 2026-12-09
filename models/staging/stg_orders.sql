-- Staging: one row per order_id.
with source as (

    select * from {{ source('raw', 'orders') }}

),

cleaned as (

    select
        nullif(trim(order_id), '')                 as order_id,
        nullif(trim(customer_id), '')              as customer_id,
        {{ parse_mixed_date('order_date') }}       as order_date_parsed,
        lower(trim(status))                        as status_raw
    from source

)

select
    order_id,
    customer_id,
    case when order_date_parsed > current_date() then null
         else order_date_parsed end                as order_date,
    case
        when status_raw in ('completed', 'complete') then 'Completed'
        when status_raw in ('returned', 'return')    then 'Returned'
        when status_raw in ('cancelled', 'canceled') then 'Cancelled'
        else 'Unknown'
    end                                            as order_status
from cleaned
where order_id is not null
qualify row_number() over (
    partition by order_id
    order by (order_date is null), order_date
) = 1
