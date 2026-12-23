select * from {{ ref('mart_funnel_daily') }}
where product > visits or cart > product or checkout > cart or payment > checkout or purchase > payment
