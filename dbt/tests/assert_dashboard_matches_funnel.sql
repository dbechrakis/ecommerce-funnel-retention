-- The dashboard table gives the totals of the funnel it is built from, step by step.
with dashboard as (
    select
        sum(visits) as visits,
        sum(purchases) as purchases,
        sum(if(step = '2. Added to cart', went_on, 0)) as cart,
        sum(if(step = '5. Bought', went_on, 0)) as bought,
        sum(if(step = '3. Began checkout', came_from, 0)) as came_from_cart
    from {{ ref('dash_funnel') }}
),
funnel as (
    select sum(visits) as visits, sum(purchase) as purchases, sum(cart) as cart from {{ ref('mart_funnel_daily') }}
)
select * from dashboard cross join funnel
where dashboard.visits != funnel.visits or dashboard.purchases != funnel.purchases or dashboard.bought != funnel.purchases
    or dashboard.cart != funnel.cart or dashboard.came_from_cart != funnel.cart
