with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

returns as (
    select * from {{ ref('stg_returns') }}
),

-- purchase behaviour per customer
customer_orders as (
    select
        customer_id,
        count(order_id)                                    as total_orders,
        count(case when is_completed = 1 then 1 end)           as completed_orders,
        sum(case when is_completed = 1 then total_amount end)  as total_spent,
        min(order_date)                                    as first_order_date,
        max(order_date)                                    as last_order_date,
        datediff('day', max(order_date), current_date())   as days_since_last_order
    from orders
    group by 1
),

-- return behaviour per customer
customer_returns as (
    select
        customer_id,
        count(return_id) as total_returns
    from returns
    group by 1
),

-- combine and segment
final as (
    select
        c.customer_id,
        c.customer_name,
        c.customer_email,
        c.city,
        c.country,
        c.signup_date,
        c.days_since_signup,

        coalesce(o.total_orders, 0)         as total_orders,
        coalesce(o.completed_orders, 0)     as completed_orders,
        coalesce(o.total_spent, 0)          as total_spent,
        o.first_order_date,
        o.last_order_date,
        coalesce(o.days_since_last_order, 999) as days_since_last_order,
        coalesce(r.total_returns, 0)        as total_returns,

        -- RFM-style segmentation (Recency + Frequency + Monetary)
        -- this is a classic e-commerce analysis technique
        case
            when coalesce(o.total_orders, 0) = 0
                then 'No Purchase'
            when o.days_since_last_order <= 30
             and o.completed_orders >= 5
             and o.total_spent >= 500
                then 'Champion'
            when o.days_since_last_order <= 60
             and o.completed_orders >= 3
                then 'Loyal'
            when o.days_since_last_order <= 90
                then 'Recent'
            when o.days_since_last_order <= 180
                then 'At Risk'
            else 'Lost'
        end as customer_segment,

        -- lifetime value rank
        ntile(4) over (order by coalesce(o.total_spent, 0) desc) as ltv_quartile

    from customers c
    left join customer_orders o  on c.customer_id = o.customer_id
    left join customer_returns r on c.customer_id = r.customer_id
)

select * from final