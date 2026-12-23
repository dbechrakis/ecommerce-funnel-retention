select count(*) events, countif(ecommerce.transaction_id is null) null_id, countif(ecommerce.transaction_id = '(not set)') not_set,
  count(distinct if(ecommerce.transaction_id != '(not set)', ecommerce.transaction_id, null)) ids,
  countif(ecommerce.purchase_revenue_in_usd is null) null_usd, countif(ecommerce.purchase_revenue_in_usd = 0) zero_usd,
  round(sum(ecommerce.purchase_revenue_in_usd)) usd, approx_quantiles(ecommerce.purchase_revenue_in_usd, 4) quartiles
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` where event_name = 'purchase'
