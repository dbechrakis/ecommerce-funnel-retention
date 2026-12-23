-- What was recorded each day. Read this before any trend: a gap here is a gap in the tracking, not in the shop.
with visits as (
    select
        session_date as day,
        count(*) as visits,
        countif(saw_product) as visits_with_product,
        countif(added_to_cart) as visits_with_cart,
        countif(began_checkout) as visits_with_checkout,
        countif(purchased) as visits_with_purchase
    from {{ ref('fct_sessions') }}
    group by day
),

events as (
    select
        event_date as day,
        countif(event_name = 'begin_checkout') as checkout_events,
        countif(event_name = 'purchase') as purchase_events,
        countif(event_name = 'purchase' and transaction_id is null) as purchases_without_id,
        countif(event_name = 'purchase' and coalesce(revenue_usd, 0) = 0) as purchases_without_amount
    from {{ ref('stg_events') }}
    group by day
)

select
    visits.*,
    events.* except (day),
    visits.day >= date '{{ var("reliable_from") }}' as funnel_is_reliable,
    visits.day between date '{{ var("orders_from") }}' and date '{{ var("orders_to") }}' as orders_are_reliable
from visits
inner join events using (day)
