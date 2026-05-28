with source as (Select * from {{source('raw', 'returns')}}),
renamed as ( 
    select return_id,
    order_id,
    customer_id,
    product_id,
    return_date,
    reason as return_reason,
    current_timestamp() as load_date,
    --derived columns
    datediff('day', return_date, current_date()) as days_since_return,
    case when reason = 'defective' then 1 else 0 end as is_defective,
    case when reason = 'changed mind' then 1 else 0 end as is_changed_mind,
    case when reason = 'wrong item' then 1 else 0 end as is_wrong_item,
    case when reason = 'other' then 1 else 0 end as is_other_reason

    from source

 )

 select * from renamed