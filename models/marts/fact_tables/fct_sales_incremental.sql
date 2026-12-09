-- Task 6: incremental version of fct_sales.
-- First run builds the whole table. Later runs only process rows whose
-- order_date is on or after the latest date already loaded, and MERGE them
-- on sales_key. ">=" (not ">") plus the merge means late rows for the latest
-- day are picked up and nothing is duplicated.
-- Full rebuild:  dbt run --select fct_sales_incremental --full-refresh
{{ config(
    materialized='incremental',
    unique_key='sales_key',
    incremental_strategy='merge'
) }}

select
    sales_key,
    order_item_id,
    order_id,
    customer_key,
    product_key,
    date_key,
    customer_id,
    product_id,
    product_category,
    order_date,
    status,
    quantity,
    unit_price,
    line_amount,
    order_amount,
    current_timestamp() as loaded_at
from {{ ref('fct_sales') }}

{% if is_incremental() %}
where order_date >= (select max(order_date) from {{ this }})
{% endif %}
