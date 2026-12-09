-- Task 10: Data Quality audit. One row per check with Pass / Fail.
--   Null Check             : critical columns that should be filled (staging)
--   Duplicate Check        : repeated keys, in RAW (before) and STG (after de-duplication)
--   Referential Integrity  : child keys that have no parent row (staging)
-- A check Fails when failed_records is above var audit_fail_threshold_pct of total records
-- (default 0, so any bad record fails).
-- Fails on RAW and on dirty-by-design columns are EXPECTED for this dataset.
{% set null_checks = [
    ('stg_customers',   'customer_id'),
    ('stg_customers',   'email'),
    ('stg_customers',   'signup_date'),
    ('stg_orders',      'customer_id'),
    ('stg_orders',      'order_date'),
    ('stg_order_items', 'quantity'),
    ('stg_order_items', 'item_price'),
    ('stg_products',    'catalog_price'),
    ('stg_payments',    'payment_amount'),
    ('stg_payments',    'payment_date')
] %}

{% set raw_duplicate_checks = [
    ('customers',   'customer_id'),
    ('products',    'product_id'),
    ('orders',      'order_id'),
    ('order_items', 'order_item_id'),
    ('payments',    'payment_id')
] %}

{% set stg_duplicate_checks = [
    ('stg_customers',   'customer_id'),
    ('stg_products',    'product_id'),
    ('stg_orders',      'order_id'),
    ('stg_order_items', 'order_item_id'),
    ('stg_payments',    'payment_id')
] %}

with checks as (

    {% for model, col in null_checks %}
    select
        'Null Check'                       as audit_check,
        'staging'                          as layer,
        '{{ model }}'                      as table_name,
        '{{ col }} is null'                as rule_description,
        count_if({{ col }} is null)        as failed_records,
        count(*)                           as total_records
    from {{ ref(model) }}
    union all
    {% endfor %}

    {% for tbl, key in raw_duplicate_checks %}
    select
        'Duplicate Check', 'raw', '{{ tbl }}', '{{ key }} appears more than once',
        count(*) - count(distinct {{ key }}),
        count(*)
    from {{ source('raw', tbl) }}
    union all
    {% endfor %}

    {% for model, key in stg_duplicate_checks %}
    select
        'Duplicate Check', 'staging', '{{ model }}', '{{ key }} appears more than once',
        count(*) - count(distinct {{ key }}),
        count(*)
    from {{ ref(model) }}
    union all
    {% endfor %}

    select
        'Referential Integrity', 'staging', 'stg_orders',
        'customer_id has no row in stg_customers',
        count_if(c.customer_id is null), count(*)
    from {{ ref('stg_orders') }} o
    left join {{ ref('stg_customers') }} c on o.customer_id = c.customer_id
    where o.customer_id is not null

    union all

    select
        'Referential Integrity', 'staging', 'stg_order_items',
        'order_id has no row in stg_orders',
        count_if(o.order_id is null), count(*)
    from {{ ref('stg_order_items') }} i
    left join {{ ref('stg_orders') }} o on i.order_id = o.order_id

    union all

    select
        'Referential Integrity', 'staging', 'stg_order_items',
        'product_id has no row in stg_products',
        count_if(p.product_id is null), count(*)
    from {{ ref('stg_order_items') }} i
    left join {{ ref('stg_products') }} p on i.product_id = p.product_id

    union all

    select
        'Referential Integrity', 'staging', 'stg_payments',
        'order_id has no row in stg_orders',
        count_if(o.order_id is null), count(*)
    from {{ ref('stg_payments') }} pay
    left join {{ ref('stg_orders') }} o on pay.order_id = o.order_id

)

select
    audit_check,
    layer,
    table_name,
    rule_description,
    failed_records,
    total_records,
    round(failed_records * 100.0 / nullif(total_records, 0), 2) as failed_pct,
    case
        when failed_records * 100.0 / nullif(total_records, 0)
             > {{ var('audit_fail_threshold_pct') }} then 'Fail'
        else 'Pass'
    end                                                         as status,
    current_timestamp()                                         as checked_at
from checks
order by audit_check, layer, table_name, rule_description
