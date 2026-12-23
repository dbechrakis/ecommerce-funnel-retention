select count(*) events, count(distinct user_pseudo_id) users, count(distinct concat(user_pseudo_id, '-', (select value.int_value from unnest(event_params) where key = 'ga_session_id'))) sessions,
  min(event_date) first_day, max(event_date) last_day, count(distinct event_date) days,
  countif(user_pseudo_id is null) no_user, countif((select value.int_value from unnest(event_params) where key = 'ga_session_id') is null) no_session, countif(user_id is not null) with_user_id
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
