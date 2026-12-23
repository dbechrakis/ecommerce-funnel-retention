with s as (
  select user_pseudo_id u, (select value.int_value from unnest(event_params) where key = 'ga_session_id') sid,
    logical_or(event_name = 'view_item') v, logical_or(event_name = 'add_to_cart') c, logical_or(event_name = 'begin_checkout') b,
    logical_or(event_name = 'add_shipping_info') sh, logical_or(event_name = 'add_payment_info') p, logical_or(event_name = 'purchase') o
  from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1, 2)
select v, c, b, sh, p, o, count(*) sessions from s group by 1,2,3,4,5,6 order by 7 desc limit 40
