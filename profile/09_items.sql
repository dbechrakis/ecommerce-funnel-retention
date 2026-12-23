select event_name, count(*) item_rows, countif(item_id is null or item_id = '(not set)') no_id, count(distinct item_id) ids, count(distinct item_name) names,
  countif(item_category in ('', '(not set)') or item_category is null) no_category, count(distinct item_category) categories, countif(price is null) no_price
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`, unnest(items) where event_name in ('view_item','add_to_cart','begin_checkout','purchase') group by 1
