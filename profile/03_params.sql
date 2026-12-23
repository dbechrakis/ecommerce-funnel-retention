select event_name, string_agg(distinct p.key order by p.key) params
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`, unnest(event_params) p
where event_name in ('view_item','add_to_cart','begin_checkout','add_shipping_info','add_payment_info','purchase','session_start','page_view','view_item_list','select_item')
group by 1
