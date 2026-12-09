{#
  Task 8: surrogate key generator.
  Usage:  {{ generate_surrogate_key(['order_id', 'order_item_id']) }}
  Hashes the listed columns with MD5; NULLs are treated as the text '_null_'
  so the same inputs always give the same key.
#}
{% macro generate_surrogate_key(field_list) -%}
md5(concat_ws('||',
    {%- for field in field_list %}
    coalesce(cast({{ field }} as varchar), '_null_'){% if not loop.last %},{% endif %}
    {%- endfor %}
))
{%- endmacro %}
