-- One row per event, with the nested fields the project needs pulled out.
select
    parse_date('%Y%m%d', event_date) as event_date,
    event_timestamp,
    event_name,
    user_pseudo_id as visitor_id,
    concat(user_pseudo_id, '-', cast({{ event_param('ga_session_id') }} as string)) as session_id,
    {{ event_param('ga_session_number') }} as session_number,
    device.category as device,
    traffic_source.source as first_source,
    traffic_source.medium as first_medium,
    nullif(ecommerce.transaction_id, '(not set)') as transaction_id,
    ecommerce.purchase_revenue_in_usd as revenue_usd
from {{ source('ga4', 'events') }}
