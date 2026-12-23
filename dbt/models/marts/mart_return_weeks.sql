-- Of the visitors first seen in a week, the share seen again 1, 2, 3... weeks later.
-- A week counts only when every visitor of the cohort could still be observed in it.
with first_visits as (
    select visitor_id, min(session_date) as first_day
    from {{ ref('fct_sessions') }}
    where is_first_visit
    group by visitor_id
),

cohorts as (
    select visitor_id, first_day, date_trunc(first_day, week(monday)) as cohort_week
    from first_visits
),

sizes as (
    select cohort_week, count(*) as visitors, max(first_day) as last_first_day
    from cohorts
    -- 1 November was a Sunday, so its week holds one day
    where cohort_week >= date '2020-11-02'
    group by cohort_week
),

grid as (
    select *
    from sizes, unnest(generate_array(1, 12)) as weeks_later
    where date_add(last_first_day, interval 7 * weeks_later day) <= date '{{ var("last_day") }}'
),

active as (
    select distinct
        cohorts.cohort_week,
        cohorts.visitor_id,
        cast(ceil(date_diff(visits.session_date, cohorts.first_day, day) / 7) as int64) as weeks_later
    from cohorts
    inner join {{ ref('fct_sessions') }} as visits using (visitor_id)
    where visits.session_date > cohorts.first_day
),

returned as (
    select cohort_week, weeks_later, count(*) as returned
    from active
    group by cohort_week, weeks_later
)

select grid.cohort_week, grid.weeks_later, grid.visitors, coalesce(returned.returned, 0) as returned
from grid
left join returned using (cohort_week, weeks_later)
