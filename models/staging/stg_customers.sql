-- Staging: one row per customer_id. Clean, cast and standardise only. No joins.
with source as (

    select * from {{ source('raw', 'customers') }}

),

cleaned as (

    select
        nullif(trim(customer_id), '')              as customer_id,
        initcap(nullif(trim(first_name), ''))      as first_name,
        initcap(nullif(trim(last_name), ''))       as last_name,
        nullif(lower(trim(email)), '')             as email,
        {{ parse_mixed_date('signup_date') }}      as signup_date_parsed,
        initcap(nullif(trim(city), ''))            as city_raw,
        upper(nullif(trim(state), ''))             as state_raw
    from source

),

standardised as (

    select
        customer_id,
        first_name,
        last_name,
        email,
        coalesce(email rlike '^[a-z0-9._%+-]+@[a-z0-9.-]+[.][a-z]{2,}$', false) as is_valid_email,

        -- a signup date in the future is bad data, so null it
        case when signup_date_parsed > current_date() then null
             else signup_date_parsed end            as signup_date,

        case city_raw
            when 'Bombay'    then 'Mumbai'
            when 'Bangalore' then 'Bengaluru'
            when 'Madras'    then 'Chennai'
            when 'Calcutta'  then 'Kolkata'
            when 'New Delhi' then 'Delhi'
            else city_raw
        end                                         as city,

        case state_raw
            when 'MH' then 'Maharashtra'
            when 'DL' then 'Delhi'
            when 'KA' then 'Karnataka'
            when 'TS' then 'Telangana'
            when 'TN' then 'Tamil Nadu'
            when 'WB' then 'West Bengal'
            when 'GJ' then 'Gujarat'
            when 'RJ' then 'Rajasthan'
            else initcap(state_raw)
        end                                         as state
    from cleaned
    where customer_id is not null

)

select *
from standardised
-- duplicates: raw has no load metadata, so prefer the row with the most complete values
qualify row_number() over (
    partition by customer_id
    order by (email is null), email
) = 1
