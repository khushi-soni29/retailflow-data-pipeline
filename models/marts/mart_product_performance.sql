with orders as (
    select * from {{ ref('stg_orders') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

returns as (
    select * from {{ ref('stg_returns') }}
),

-- total sales per product
product_sales as (
    select
        product_id,
        count(order_id)                                   as total_orders,
        coalesce(sum(case when is_completed = 1 then 1 else 0 end), 0)     as completed_orders,
        coalesce(sum(case when is_completed = 1 then total_amount end), 0) as total_revenue,
        coalesce(sum(quantity), 0)                                     as total_units_sold
    from orders
    group by 1
),

-- total returns per product
product_returns as (
    select
        product_id,
        count(return_id)                    as total_returns,
        count(distinct return_reason)       as unique_return_reasons
    from returns
    group by 1
),

-- join everything together
final as (
    select
        p.product_id,
        p.product_name,
        p.category,
        p.unit_price,
        p.is_low_stock,

        coalesce(s.total_orders, 0)       as total_orders,
        coalesce(s.completed_orders, 0)   as completed_orders,
        coalesce(s.total_revenue, 0)      as total_revenue,
        coalesce(s.total_units_sold, 0)   as total_units_sold,
        coalesce(r.total_returns, 0)      as total_returns,

        -- return rate: what % of completed orders got returned
        case
            when coalesce(s.completed_orders, 0) = 0 then 0
            else round(coalesce(r.total_returns,0) * 100.0 / s.completed_orders, 2)
        end as return_rate_pct,

        -- revenue rank within category (window function)
        rank() over (
            partition by p.category
            order by coalesce(s.total_revenue, 0) desc
        ) as revenue_rank_in_category

    from products p
    left join product_sales s  on p.product_id = s.product_id
    left join product_returns r on p.product_id = r.product_id
)

select * from final
order by total_revenue desc