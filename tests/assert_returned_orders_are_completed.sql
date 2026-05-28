-- You can only return a completed order
-- If a pending/cancelled order shows up in returns, data is corrupt

select
    r.return_id,
    r.order_id,
    o.status
from {{ ref('stg_returns') }} r
left join {{ ref('stg_orders') }} o
    on r.order_id = o.order_id
where o.status != 'completed'