-- Staging: one row per order_item_id.
-- Bad quantities are NOT dropped here; they are cast to NULL or kept and
-- flagged, and the intermediate layer decides what to reject.
with source as (

    select * from {{ source('raw', 'order_items') }}

),

cleaned as (

    select
        nullif(trim(order_item_id), '')            as order_item_id,
        nullif(trim(order_id), '')                 as order_id,
        nullif(trim(product_id), '')               as product_id,
        try_to_number(trim(quantity))              as quantity,      -- "two" or blank -> NULL
        {{ clean_number('item_price') }}           as item_price
    from source

)

select
    *,
    coalesce(quantity > 0, false) as is_valid_quantity
from cleaned
where order_item_id is not null
qualify row_number() over (
    partition by order_item_id
    order by (item_price is null), item_price
) = 1
