-- One row per visit, with the furthest step it reached.
with events as (
    select * from {{ ref('stg_events') }}
),

sessions as (
    select
        session_id,
        any_value(visitor_id) as visitor_id,
        min(event_date) as session_date,
        min(event_timestamp) as started_at,
        min(session_number) as session_number,
        min_by(device, event_timestamp) as device,
        any_value(first_source) as first_source,
        any_value(first_medium) as first_medium,
        logical_or(event_name = 'first_visit') as is_first_visit,
        logical_or(event_name = 'view_item') as saw_product,
        logical_or(event_name = 'add_to_cart') as added_to_cart,
        logical_or(event_name = 'begin_checkout') as began_checkout,
        logical_or(event_name = 'add_payment_info') as entered_payment,
        logical_or(event_name = 'purchase') as purchased
    from events
    group by session_id
)

select
    session_id,
    visitor_id,
    session_date,
    started_at,
    session_number,
    is_first_visit,
    if(session_number > 1, 'returning', 'new') as visitor_type,
    device,
    case
        when first_source = '(data deleted)' or first_medium = '(data deleted)' then 'Hidden by Google'
        when first_source like '%googlemerchandisestore%' then 'Own site'
        when first_medium = '(none)' then 'Direct'
        when first_medium = 'cpc' then 'Paid search'
        when first_medium = 'organic' then 'Organic search'
        when first_medium = 'referral' then 'Other sites'
        else 'Hidden by Google'
    end as first_channel,
    saw_product,
    added_to_cart,
    began_checkout,
    entered_payment,
    purchased,
    -- A visit that reached a step counts for the steps before it, even when their event is missing.
    -- A cart filled on an earlier visit is the usual reason.
    case
        when purchased then 5
        when entered_payment then 4
        when began_checkout then 3
        when added_to_cart then 2
        when saw_product then 1
        else 0
    end as furthest_step
from sessions
