with s as (select user_pseudo_id u, (select value.int_value from unnest(event_params) where key = 'ga_session_id') sid, any_value(device.category) dev, min((select value.int_value from unnest(event_params) where key = 'ga_session_number')) n,
 logical_or(event_name='view_item') v, logical_or(event_name='add_to_cart') c, logical_or(event_name='begin_checkout') b, logical_or(event_name='add_payment_info') p, logical_or(event_name='purchase') o
 from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` where _table_suffix >= '20201201' group by 1,2)
select dev, n>1 returning, count(*) sessions, countif(v) v, countif(c) c, countif(b) b, countif(p) p, countif(o) o from s group by 1,2 order by 1,2
