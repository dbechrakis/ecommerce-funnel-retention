-- The one table behind the Looker Studio dashboard: a row per step for each day and segment.
-- visits and purchases sit on the first step only, so that their sum is right on a chart without steps.
with daily as (
    select * from {{ ref('mart_funnel_daily') }}
),

steps as (
    select
        day,
        if(day < date '2020-12-20', '1. Until 19 December', '2. From 20 December') as period,
        visitor_type,
        device,
        first_channel,
        step.*
    from daily,
        unnest([
            struct('1. Saw a product' as step, visits as came_from, product as went_on, visits as visits, purchase as purchases),
            struct('2. Added to cart', product, cart, 0, 0),
            struct('3. Began checkout', cart, checkout, 0, 0),
            struct('4. Entered payment', checkout, payment, 0, 0),
            struct('5. Bought', payment, purchase, 0, 0)
        ]) as step
)

select * from steps
