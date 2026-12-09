-- Staging: one row per product_id.
with source as (

    select * from {{ source('raw', 'products') }}

),

cleaned as (

    select
        nullif(trim(product_id), '')                                  as product_id,
        replace(initcap(nullif(trim(product_name), '')), 'Usb-C', 'USB-C') as product_name,
        coalesce(initcap(nullif(trim(category), '')), 'Unknown')      as category,
        {{ clean_number('price') }}                                   as price_parsed
    from source

)

select
    product_id,
    product_name,
    category,
    -- a zero or negative price is invalid, so null it
    case when price_parsed > 0 then price_parsed end as catalog_price
from cleaned
where product_id is not null
qualify row_number() over (
    partition by product_id
    order by (catalog_price is null), catalog_price
) = 1
