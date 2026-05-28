with source as (
    select * from {{ source('raw', 'orders') }}
),

renamed as(
    Select 
    order_id ,
    customer_id,
    order_date,
    product_id,
    quantity,
    unit_price,
    total_amount,
    status,

    --derived columns
    year(order_date) as order_year,
    month(order_date) as order_month,
    dayname(order_date) as order_day_of_week,

    --completed orders only 
    case when status = 'completed' then 1 else 0 end as is_completed,
    case when status = 'cancelled' then 1 else 0 end as is_cancelled,
    case when status = 'returned' then 1 else 0 end as is_returned


    from source
)

select * from renamed 