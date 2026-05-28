with orders as (
    select * from {{ ref('stg_orders') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

-- join orders with product info
orders_enriched as (
    select
        o.order_date,
        o.order_year,
        o.order_month,
        o.order_day_of_week,
        o.order_id,
        o.customer_id,
        o.quantity,
        o.total_amount,
        o.status,
        o.is_completed,
        p.category,
        p.product_name
    from orders o
    left join products p on o.product_id = p.product_id
),

-- aggregate by day + category
daily_summary as (
    select
        order_date,
        order_year,
        order_month,
        order_day_of_week,
        category,

        count(order_id) as total_orders,
        count(case when is_completed = 1 then 1 end) as completed_orders,
        coalesce(
    sum(case when is_completed = 1 then total_amount end),
    0
) as revenue,
        coalesce(sum(quantity), 0) as units_sold,
        round(avg(total_amount), 2) as avg_order_value,

        -- running revenue (window function)
        sum(sum(case when is_completed = 1 then total_amount end))
            over (partition by category order by order_date)
            as cumulative_revenue

    from orders_enriched
    group by 1, 2, 3, 4, 5
)

select * from daily_summary