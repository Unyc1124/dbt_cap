-- Staging: one row per payment_id.
with source as (

    select * from {{ source('raw', 'payments') }}

),

cleaned as (

    select
        nullif(trim(payment_id), '')               as payment_id,
        nullif(trim(order_id), '')                 as order_id,
        -- lower-case, turn "_" and "-" into spaces, squeeze repeated spaces
        regexp_replace(lower(trim(payment_method)), '[ _-]+', ' ') as method_raw,
        {{ clean_number('amount') }}               as amount,        -- negative = refund
        {{ parse_mixed_date('payment_date') }}     as payment_date_parsed
    from source

)

select
    payment_id,
    order_id,
    case
        when method_raw in ('credit card', 'cc')                    then 'Credit Card'
        when method_raw in ('debit card', 'dc')                     then 'Debit Card'
        when method_raw = 'upi'                                     then 'UPI'
        when method_raw in ('net banking', 'netbanking', 'nb')      then 'Net Banking'
        when method_raw in ('cash on delivery', 'cod')              then 'Cash on Delivery'
        when method_raw in ('wallet', 'e wallet')                   then 'Wallet'
        else 'Unknown'
    end                                            as payment_method,
    amount                                         as payment_amount,
    case when payment_date_parsed > current_date() then null
         else payment_date_parsed end              as payment_date
from cleaned
where payment_id is not null
qualify row_number() over (
    partition by payment_id
    order by (amount is null), amount
) = 1
