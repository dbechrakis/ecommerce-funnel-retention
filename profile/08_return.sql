with u as (select user_pseudo_id u, count(distinct event_date) days, date_diff(max(parse_date('%Y%m%d', event_date)), min(parse_date('%Y%m%d', event_date)), day) span,
  logical_or(event_name = 'first_visit') has_first, logical_or(event_name = 'purchase') bought from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1)
select least(days, 6) active_days, count(*) users, countif(has_first) with_first_visit, countif(bought) buyers, countif(span >= 7) seen_after_7d, countif(span >= 28) seen_after_28d from u group by 1 order by 1
