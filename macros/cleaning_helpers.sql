{#
  parse_mixed_date: the raw files hold dates in 5 text formats.
    2024-12-19   -> YYYY-MM-DD
    19/12/2024   -> DD/MM/YYYY
    12-19-2024   -> MM-DD-YYYY
    Dec 19, 2024 -> Mon DD, YYYY
    2024/12/19   -> YYYY/MM/DD
  Blank or unrecognised values return NULL.
#}
{% macro parse_mixed_date(column_name) -%}
case
    when trim({{ column_name }}) rlike '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        then try_to_date(trim({{ column_name }}), 'YYYY-MM-DD')
    when trim({{ column_name }}) rlike '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        then try_to_date(trim({{ column_name }}), 'DD/MM/YYYY')
    when trim({{ column_name }}) rlike '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
        then try_to_date(trim({{ column_name }}), 'MM-DD-YYYY')
    when trim({{ column_name }}) rlike '^[0-9]{4}/[0-9]{2}/[0-9]{2}$'
        then try_to_date(trim({{ column_name }}), 'YYYY/MM/DD')
    when trim({{ column_name }}) rlike '^[A-Za-z]{3} [0-9]{2}, [0-9]{4}$'
        then try_to_date(trim({{ column_name }}), 'Mon DD, YYYY')
    else null
end
{%- endmacro %}


{#
  clean_number: strips currency text ("Rs. ", the rupee sign, commas, spaces)
  and casts to a decimal. Non-numeric text such as "two" returns NULL.
  A leading minus sign is kept (refunds, bad negative prices).
#}
{% macro clean_number(column_name, precision=12, scale=2) -%}
try_to_decimal(
    nullif(regexp_replace(trim({{ column_name }}), '[^0-9.-]', ''), ''),
    {{ precision }}, {{ scale }}
)
{%- endmacro %}
