with u as (select user_pseudo_id u, min(if(event_name='first_visit',parse_date('%Y%m%d',event_date),null)) f from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` group by 1),
a as (select distinct user_pseudo_id u, parse_date('%Y%m%d',event_date) d from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`)
select date_trunc(f,week(monday)) cohort, count(distinct u.u) users,
 count(distinct if(date_diff(d,f,day) between 1 and 7,u.u,null)) d1_7, count(distinct if(date_diff(d,f,day) between 8 and 14,u.u,null)) d8_14, count(distinct if(date_diff(d,f,day) between 15 and 21,u.u,null)) d15_21, count(distinct if(date_diff(d,f,day) between 22 and 28,u.u,null)) d22_28, countif(d<f) before_first
from u join a on a.u=u.u where f is not null group by 1 order by 1
