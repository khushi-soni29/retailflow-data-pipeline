with source as (
    Select * from  {{ source('raw', 'products')}}
)
,
renamed as (
    Select product_id,
    product_name ,
    category,
    price as unit_price,
    current_timestamp() AS load_date,
    stock ,
    -- flag low stock items
    case when stock < 10 then 1 else 0 end as is_low_stock
    
    from source 
)

select * from renamed