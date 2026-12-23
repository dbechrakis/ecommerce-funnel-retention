-- Every session in the raw events appears once in fct_sessions, and every purchase event belongs to an order.
with raw as (
    select
        count(distinct concat(user_pseudo_id, '-', cast({{ event_param('ga_session_id') }} as string))) as sessions,
        countif(event_name = 'purchase') as purchases
    from {{ source('ga4', 'events') }}
),
built as (
    select
        (select count(*) from {{ ref('fct_sessions') }}) as sessions,
        (select sum(purchase_events) from {{ ref('fct_orders') }}) as purchases
)
select * from raw cross join built
where raw.sessions != built.sessions or raw.purchases != built.purchases
