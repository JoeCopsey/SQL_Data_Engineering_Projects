-- .read Lessons/1.26/1.26_date_functions.sql

select job_posted_date,
    job_posted_date::DATE as date,
    job_posted_date::time as time,
    job_posted_date::TIMESTAMP as timestamp,
    job_posted_date::TIMESTAMPTZ as timestamptz,
    
from job_postings_fact
order by random()
limit 20;

select 
    extract(year from job_posted_date) as year    ,
    extract(month from job_posted_date) as month    ,
    count(job_id) as job_count
from job_postings_fact
where job_title_short = 'Data Engineer'
group by year, month
order by year, month
limit 30;

select 
    job_posted_date,
from job_postings_fact
limit 20;

select 
    job_posted_date,
    date_trunc('year', job_posted_date) as year,
    date_trunc('month', job_posted_date) as month,
    date_trunc('day', job_posted_date) as day,
    date_trunc('hour', job_posted_date) as hour
from job_postings_fact
order by random()
limit 20;

select 
    date_trunc('month', job_posted_date) as period,
    count(job_id) as job_count
from job_postings_fact
where 
    date_trunc('year', job_posted_date) = '2024-01-01'
    --extract(year from job_posted_date) =2024 
    and job_title_short = 'Data Engineer'
group by date_trunc('month', job_posted_date)
order by date_trunc('month', job_posted_date)
limit 30;

SELECT 
    CURRENT_TIMESTAMP :: timestamptz as t_here,
    CURRENT_TIMESTAMP at time zone 'EST' as t_there;

select 
    job_posted_date,
    job_posted_date at time zone 'UTC' at time zone 'EST'
from job_postings_fact
order by random()
limit 20;
