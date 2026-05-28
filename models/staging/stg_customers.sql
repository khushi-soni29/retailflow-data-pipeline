with source as (
    Select * from {{ source('raw', 'customers')}}
),


renamed as (
    Select 
    customer_id,
    name AS customer_name,
    email as customer_email,
    city,
    country,
    signup_date,
    current_timestamp() AS load_date,
    --derived column : like How many days since signup 
    datediff('day', signup_date, current_date()) AS days_since_signup 
    from source
)

Select * from renamed