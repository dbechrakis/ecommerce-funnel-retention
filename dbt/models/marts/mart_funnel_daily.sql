-- Visits that reached each step, for the days on which every step was recorded.
select
    session_date as day,
    visitor_type,
    device,
    first_channel,
    count(*) as visits,
    countif(furthest_step >= 1) as product,
    countif(furthest_step >= 2) as cart,
    countif(furthest_step >= 3) as checkout,
    countif(furthest_step >= 4) as payment,
    countif(furthest_step >= 5) as purchase
from {{ ref('fct_sessions') }}
where session_date >= date '{{ var("reliable_from") }}'
group by day, visitor_type, device, first_channel
