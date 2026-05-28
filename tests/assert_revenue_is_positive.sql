-- Revenue should never be negative
-- If this returns rows, something is wrong upstream

select *
from {{ ref('mart_daily_revenue') }}
where revenue < 0