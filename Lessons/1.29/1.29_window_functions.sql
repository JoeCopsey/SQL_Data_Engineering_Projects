-- count rows with aggregation
select count(*) from job_postings_fact;


--count rows window function
select 
    job_id,
    count(*) OVER ()
from job_postings_fact
limit 20
;

--partition by 

select 
    job_id,
    job_title_short,
  --  company_id,
    salary_hour_avg,
    round(avg(salary_hour_avg) over(
        partition by job_title_short, company_id
    ),2) as av_by_title
from job_postings_fact
where salary_hour_avg is not null
order by random ()
limit 20;

--order by 

select 
    job_id,
    job_title_short,
    salary_hour_avg,
    dense_rank() over(
        partition by job_title_short
        order by salary_hour_avg desc
    ) as av_by_title
from job_postings_fact
where salary_hour_avg is not null
order by salary_hour_avg desc
limit 20;

-- running average using partition and order
with t1 as (
select 
    job_posted_date,
    job_title_short,
    salary_hour_avg,
    avg(salary_hour_avg) over(
        partition by job_title_short
        order by job_posted_date 
    ) as running_av_hr_by_title,
    rank() over(
        partition by job_title_short
        order by job_posted_date 
    ) as posted_rank
from job_postings_fact
where salary_hour_avg is not null
--having salary_rank <6
order by job_title_short, job_posted_date
)

select * from t1 where posted_rank <6;

-- rank vs dense rank

select 
    job_id,
    job_title_short,
    salary_hour_avg,
    rank() over(
        partition by job_title_short
        order by salary_hour_avg desc
    ) as rank_by_title,
    dense_rank() over(
        partition by job_title_short
        order by salary_hour_avg desc
    ) as d_rank_by_title
from job_postings_fact
where salary_hour_avg is not null
    and job_title_short like 'Data A%'
order by salary_hour_avg desc
limit 20;

--ROW_NUMBER() - new job_id     

select 
    ROW_NUMBER() over(
        order by job_posted_date
    ), 
    * 
from job_postings_fact
order by job_posted_date
limit 40;

-- lag()
select 
    job_id,
    company_id,
    job_title_short,
    job_posted_date,
    salary_year_avg,
    lag(salary_year_avg, 1) over (
        partition by company_id
        order by job_posted_date
    ) as prev_salary
from job_postings_fact
where salary_year_avg is not null
order by company_id, job_posted_date
limit 40;


