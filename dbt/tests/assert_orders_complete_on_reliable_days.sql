select * from {{ ref('mart_tracking_daily') }}
where orders_are_reliable and (purchases_without_id > 0.15 * purchase_events or purchases_without_amount > 0.15 * purchase_events)
