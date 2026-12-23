with d as (
select 'device' dim, device.category value, user_pseudo_id u from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
union all select 'os', device.operating_system, user_pseudo_id from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
union all select 'browser', device.web_info.browser, user_pseudo_id from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
union all select 'first_channel', concat(traffic_source.source,' / ',traffic_source.medium), user_pseudo_id from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
union all select 'country', geo.country, user_pseudo_id from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
union all select 'platform', platform, user_pseudo_id from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`)
select dim, value, count(distinct u) users from d group by 1,2 qualify row_number() over (partition by dim order by users desc) <= 10 order by 1, 3 desc
