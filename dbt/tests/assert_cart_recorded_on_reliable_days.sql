-- The reliable window is an assumption about the tracking, so it is tested: every day in it has carts
-- from at least one in ten visits that saw a product.
select * from {{ ref('mart_tracking_daily') }}
where funnel_is_reliable and visits_with_cart < 0.1 * visits_with_product
