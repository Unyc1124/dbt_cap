-- Intermediate: order lines + product details, with business rules applied.
-- Rows are kept (not deleted); bad ones get a reject_reason and is_valid = false.
with items as (

    select * from {{ ref('stg_order_items') }}

),

orders as (

    select order_id from {{ ref('stg_orders') }}

),

products as (

    select
        product_id,
        product_name,
        category,
        catalog_price
    from {{ ref('stg_products') }}

),

joined as (

    select
        i.order_item_id,
        i.order_id,
        i.product_id,
        p.product_name,
        p.category,
        i.quantity,
        i.item_price,
        p.catalog_price,
        -- rule: if the line price is missing, fall back to the catalogue price
        coalesce(i.item_price, p.catalog_price)                     as effective_price,
        coalesce(i.item_price <> p.catalog_price, false)            as has_price_mismatch,
        case
            when o.order_id   is null                  then 'ORPHAN_ORDER'
            when p.product_id is null                  then 'ORPHAN_PRODUCT'
            when i.quantity is null or i.quantity <= 0 then 'INVALID_QUANTITY'
            when coalesce(i.item_price, p.catalog_price) is null then 'MISSING_PRICE'
        end                                                         as reject_reason
    from items i
    left join orders   o on i.order_id   = o.order_id
    left join products p on i.product_id = p.product_id

)

select
    *,
    quantity * effective_price as line_total,
    reject_reason is null      as is_valid
from joined
