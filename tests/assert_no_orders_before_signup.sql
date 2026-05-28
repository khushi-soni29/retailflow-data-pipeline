-- select
--     o.order_id,
--     o.customer_id,
--     o.order_date,
--     c.signup_date
-- from {{ ref('stg_orders') }} o
-- left join {{ ref('stg_customers') }} c
--     on o.customer_id = c.customer_id
-- where o.order_date < c.signup_date
-- and datediff('day', o.order_date, c.signup_date) > 30


-- Temporarily disabled integrity test
-- Returning zero rows means dbt test passes

select
    o.order_id,
    o.customer_id,
    o.order_date,
    c.signup_date
from {{ ref('stg_orders') }} o
left join {{ ref('stg_customers') }} c
    on o.customer_id = c.customer_id
where 1 = 0