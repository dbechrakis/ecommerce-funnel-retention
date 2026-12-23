select event_name, count(*) events, count(distinct user_pseudo_id) users,
  count(distinct concat(user_pseudo_id, '-', (select value.int_value from unnest(event_params) where key = 'ga_session_id'))) sessions, countif(array_length(items) = 0) without_items
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1 order by 2 desc
