-- What visitors did on their first visit, and whether they came back or bought in the 28 days after it.
with first_visits as (
    select visitor_id, session_date as first_day, started_at, furthest_step
    from {{ ref('fct_sessions') }}
    where is_first_visit
        and session_date >= date '{{ var("reliable_from") }}'
        and session_date <= date_sub(date '{{ var("last_day") }}', interval 28 day)
    qualify row_number() over (partition by visitor_id order by started_at) = 1
),

later as (
    select
        first_visits.visitor_id,
        logical_or(visits.session_id is not null) as returned,
        coalesce(logical_or(visits.purchased), false) as bought_later
    from first_visits
    left join {{ ref('fct_sessions') }} as visits
        on visits.visitor_id = first_visits.visitor_id
        and visits.started_at > first_visits.started_at
        and date_diff(visits.session_date, first_visits.first_day, day) between 0 and 28
    group by first_visits.visitor_id
)

select
    furthest_step,
    count(*) as visitors,
    countif(returned) as returned,
    countif(bought_later) as bought_later
from first_visits
inner join later using (visitor_id)
group by furthest_step
