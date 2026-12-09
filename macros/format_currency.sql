{#
  Task 8: currency formatter for display columns.
  Usage:  {{ format_currency('revenue') }}              -> ₹1,234,567.50
          {{ format_currency('sum(amount)', 'Rs. ') }}  -> Rs. 1,234,567.50
  Keep the numeric column for calculations; use this only for display.
  Default symbol comes from the project var currency_symbol.
#}
{% macro format_currency(column_name, symbol=none, decimals=2) -%}
{%- set sym = symbol if symbol is not none else var('currency_symbol', 'Rs. ') -%}
case when {{ column_name }} is null then null
     else '{{ sym }}' || trim(to_varchar(round({{ column_name }}, {{ decimals }}), '999,999,999,999,990.{{ '0' * decimals }}'))
end
{%- endmacro %}
