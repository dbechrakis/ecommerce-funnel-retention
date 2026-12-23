select 'device' dim, device.category value, count(distinct user_pseudo_id) users from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1, 2
union all select 'os', device.operating_system, count(distinct user_pseudo_id) from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1, 2
union all select 'browser', device.web_info.browser, count(distinct user_pseudo_id) from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1, 2
union all select 'first_medium', traffic_source.medium, count(distinct user_pseudo_id) from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1, 2
union all select 'first_source', traffic_source.source, count(distinct user_pseudo_id) from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1, 2
union all select 'country', geo.country, count(distinct user_pseudo_id) from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1, 2
qualify row_number() over (partition by dim order by users desc) <= 12
order by 1, 3 desc
