-- Most purchase events carry an id and an amount on every day of the window. Outside it most of them do not.
-- The worst day inside it is 30 December, with 15 of 37 missing. Those events are left out of the order values.
select * from {{ ref('mart_tracking_daily') }}
where orders_are_reliable != (purchases_without_id < 0.5 * purchase_events and purchases_without_amount < 0.5 * purchase_events)
