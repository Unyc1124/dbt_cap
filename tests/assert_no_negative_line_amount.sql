-- Singular test: no sales line may have a zero or negative amount.
select order_item_id, quantity, unit_price, line_amount
from {{ ref('fct_sales') }}
where line_amount <= 0
