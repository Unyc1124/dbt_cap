{#
  Task 7: Type 2 Slowly Changing Dimension on customers.
  Tracks changes to city, state and email. When one of them changes, dbt closes the
  old row (sets dbt_valid_to) and inserts a new row (dbt_valid_to = NULL).
  Run with:  dbt snapshot
#}
{% snapshot customers_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='customer_id',
        strategy='check',
        check_cols=['city', 'state', 'email']
    )
}}

select
    customer_id,
    first_name,
    last_name,
    email,
    city,
    state,
    signup_date
from {{ ref('stg_customers') }}

{% endsnapshot %}
