from google.cloud import bigquery
c = bigquery.Client(location="US")
D = "`ecommerce-funnel-518607.funnel_ci`"
Q = {
"step3 first visits by cart event": f"""with f as (select * from {D}.fct_sessions where is_first_visit and session_date between '2020-11-26' and '2021-01-03')
 select f.furthest_step, f.added_to_cart, count(distinct f.visitor_id) n, count(distinct l.visitor_id) returned, count(distinct if(l.purchased,l.visitor_id,null)) bought
 from f left join {D}.fct_sessions l on l.visitor_id=f.visitor_id and l.started_at>f.started_at and date_diff(l.session_date,f.session_date,day)<=28 where f.furthest_step>=2 group by 1,2 order by 1,2""",
"events per visit and same-day second visitor": f"""with s as (select session_id, count(*) ev, max(event_timestamp)-min(event_timestamp) len, countif(event_name='begin_checkout') bc from {D}.stg_events group by 1)
 select f.furthest_step, f.added_to_cart, f.visitor_type, count(*) n, approx_quantiles(ev,2)[offset(1)] med_events, approx_quantiles(len/1e6,2)[offset(1)] med_sec, avg(bc) from {D}.fct_sessions f join s using(session_id) where f.session_date>='2020-11-26' and furthest_step between 2 and 4 group by 1,2,3 order by 1,2,3""",
"last pages of stopped checkouts": """with x as (select user_pseudo_id u,(select value.int_value from unnest(event_params) where key='ga_session_id') s, event_name e, event_timestamp t,(select value.string_value from unnest(event_params) where key='page_title') p from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` where _table_suffix>='20201126'),
 z as (select u,s,array_agg(p order by t desc limit 1)[offset(0)] last_page, logical_or(e='begin_checkout') b, logical_or(e in('add_payment_info','purchase')) p from x group by 1,2) select last_page, count(*) n from z where b and not p group by 1 order by 2 desc limit 12""",
"30 dec purchases": f"""select visitor_id, count(*) n, countif(transaction_id is null) no_id, count(distinct session_id) s from {D}.stg_events where event_name='purchase' and event_date='2020-12-30' group by 1 order by 2 desc limit 4""",
}
for k, q in Q.items():
    print("##", k)
    for r in c.query(q).result():
        print("   ", " | ".join(str(v)[:60] for v in r.values()))
