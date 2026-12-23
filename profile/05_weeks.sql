select date_trunc(parse_date('%Y%m%d', event_date), week(monday)) week, count(distinct event_date) days, count(*) events,
  count(distinct user_pseudo_id) users, count(distinct if(event_name = 'first_visit', user_pseudo_id, null)) new_users,
  countif(event_name = 'view_item') view_item, countif(event_name = 'add_to_cart') cart, countif(event_name = 'begin_checkout') checkout,
  countif(event_name = 'add_shipping_info') shipping, countif(event_name = 'add_payment_info') payment, countif(event_name = 'purchase') purchase
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1 order by 1
