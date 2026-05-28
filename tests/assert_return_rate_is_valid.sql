-- Return rate must be between 0 and 100
-- A value outside this range means a calculation bug

select *
from {{ ref('mart_product_performance') }}
where return_rate_pct < 0
   or return_rate_pct > 100