-- .read Lessons/1.22/1.22_DDL_DML_Pt2.sql

CREATE or replace TABLE staging.job_postings_flat as
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.job_title,
    jpf.job_location,
    jpf.job_via,
    jpf.job_schedule_type,
    jpf.job_work_from_home,
    jpf.search_location,
    jpf.job_posted_date,
    jpf.job_no_degree_mention,
    jpf.job_health_insurance,
    jpf.job_country,
    jpf.salary_rate,
    jpf.salary_year_avg,
    jpf.salary_hour_avg,
    cd.company_id,
    cd.name as company_name
FROM data_jobs.job_postings_fact AS jpf
LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id
;


select * from staging.job_postings_flat
limit 10;


CREATE or replace VIEW main.priority_jobs_flat_view as
select jpf.* 
from staging.job_postings_flat as jpf
join staging.priority_roles as pr
    on pr.role_name = jpf.job_title_short
where priority_lvl =1
--limit 20
;

select 
    job_title_short,
    count(*) 
from main.priority_jobs_flat_view
group by job_title_short
order by count(*) desc;

create or replace temporary table senior_jobs_flat_temp as 
SELECT *
from main.priority_jobs_flat_view
where job_title_short = 'Senior Data Engineer';

select 
    job_title_short,
    count(*) 
from senior_jobs_flat_temp
group by job_title_short
order by count(*) desc;

select count(*) from staging.job_postings_flat
union all
select count(*) from main.priority_jobs_flat_view
union all
select count(*) from senior_jobs_flat_temp;

DELETE FROM staging.job_postings_flat
where job_posted_date < '2024-01-01' --remove old listings
;

select count(*) from staging.job_postings_flat
union all
select count(*) from main.priority_jobs_flat_view
union all
select count(*) from senior_jobs_flat_temp;

truncate table staging.job_postings_flat;

select * from staging.job_postings_flat;

insert into staging.job_postings_flat
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.job_title,
    jpf.job_location,
    jpf.job_via,
    jpf.job_schedule_type,
    jpf.job_work_from_home,
    jpf.search_location,
    jpf.job_posted_date,
    jpf.job_no_degree_mention,
    jpf.job_health_insurance,
    jpf.job_country,
    jpf.salary_rate,
    jpf.salary_year_avg,
    jpf.salary_hour_avg,
    cd.company_id,
    cd.name as company_name
FROM data_jobs.job_postings_fact AS jpf
LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id
where job_posted_date >= '2024-01-01'
;

select count(*) from staging.job_postings_flat
union all
select count(*) from main.priority_jobs_flat_view
union all
select count(*) from senior_jobs_flat_temp;
