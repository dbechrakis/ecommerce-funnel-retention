-- Share of visits with a purchase, per segment, with a 95% interval.
-- One visitor can make many visits, so the interval treats the visitor as the unit (delta method for a ratio of sums).
with visits as (
    select * from {{ ref('fct_sessions') }}
    where session_date >= date '{{ var("reliable_from") }}'
),

labelled as (
    select visitor_id, purchased, dimension, segment
    from visits,
        unnest([
            struct('all' as dimension, 'all' as segment),
            struct('visitor_type', visitor_type),
            struct('device', device),
            struct('first_channel', first_channel),
            struct('period', if(session_date < date '2020-12-20', '26 Nov to 19 Dec', '20 Dec to 31 Jan'))
        ])
),

per_visitor as (
    select dimension, segment, visitor_id, count(*) as visits, countif(purchased) as purchases
    from labelled
    group by dimension, segment, visitor_id
),

rates as (
    select
        *,
        sum(purchases) over (partition by dimension, segment) / sum(visits) over (partition by dimension, segment) as rate
    from per_visitor
),

summed as (
    select
        dimension,
        segment,
        count(*) as visitors,
        sum(visits) as visits,
        sum(purchases) as purchases,
        any_value(rate) as rate,
        sqrt(count(*) / (count(*) - 1) * sum(pow(purchases - rate * visits, 2))) / sum(visits) as standard_error
    from rates
    group by dimension, segment
)

select
    *,
    greatest(rate - 1.959964 * standard_error, 0) as rate_low,
    rate + 1.959964 * standard_error as rate_high
from summed
