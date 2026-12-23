-- One row per order. A repeated purchase event with the same order id counts once.
-- An event without an id counts once per visit and amount: on 30 December one visit sent 14 of them.
-- Google's obfuscation put a few ids on orders of different visitors, so the visitor is part of the key.
with purchases as (
    select * from {{ ref('stg_events') }}
    where event_name = 'purchase'
)

select
    concat(visitor_id, '-', coalesce(transaction_id, concat('no-id-', session_id, '-', cast(coalesce(revenue_usd, 0) as string)))) as order_key,
    any_value(visitor_id) as visitor_id,
    min_by(session_id, event_timestamp) as session_id,
    min(event_date) as order_date,
    any_value(transaction_id) as transaction_id,
    max(revenue_usd) as revenue_usd,
    count(*) as purchase_events
from purchases
group by order_key
