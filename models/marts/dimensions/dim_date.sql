-- Mart (Task 4): calendar dimension, one row per day.
-- Range comes from project vars dim_date_start and dim_date_days
-- (default: 2023-01-01 for 1826 days, to the end of 2027).
with spine as (

    select
        dateadd(day, row_number() over (order by seq4()) - 1,
                '{{ var("dim_date_start") }}'::date) as date_day
    from table(generator(rowcount => {{ var('dim_date_days') }}))

)

select
    to_number(to_char(date_day, 'YYYYMMDD'))        as date_key,
    date_day,
    year(date_day)                                  as calendar_year,
    quarter(date_day)                               as calendar_quarter,
    month(date_day)                                 as calendar_month,
    monthname(date_day)                             as month_name,
    to_char(date_day, 'YYYY-MM')                    as year_month,
    day(date_day)                                   as day_of_month,
    weekofyear(date_day)                            as week_of_year,
    dayname(date_day)                               as day_name,
    dayname(date_day) in ('Sat', 'Sun')             as is_weekend
from spine
