-- Mart (Task 4): product dimension, one row per product.
select
    {{ generate_surrogate_key(['product_id']) }} as product_key,
    product_id,
    product_name,
    category,
    catalog_price                                 as current_price
from {{ ref('stg_products') }}
