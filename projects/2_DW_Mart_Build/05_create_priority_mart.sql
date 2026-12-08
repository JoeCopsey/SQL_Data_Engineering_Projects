-- .read projects/2_DW_Mart_Build/05_create_priority_mart.sql

-- step 5: create priority roles mart

--drop exisiting schema
drop schema if exists priority_mart CASCADE;
create schema priority_mart;

--create priority_roles
select '=== loading priority_roles ===' as info;

create table priority_mart.priority_roles (
    role_id int primary key,
    role_name varchar,
    priority_lvl int
);

insert into priority_mart.priority_roles 
    (role_id, role_name, priority_lvl)
values 
    (1, 'Data Engineer', 2),
    (2, 'Senior Data Engineer', 1),
    (3, 'Software Engineer', 3),
    (4, 'Data Analyst', 3)
;

Select * from priority_mart.priority_roles;
    
-- create initial priority mart
select '=== loading snapshot for priority mart ===' as info;

CREATE or replace TABLE priority_mart.priority_jobs_snapshot (
    job_id int primary key,
    job_title_short varchar,
    company_name varchar,
    job_posted_date timestamp,
    salary_year_avg double,
    priority_lvl int,
    updated_at timestamp
);

insert into priority_mart.priority_jobs_snapshot (
    job_id ,
    job_title_short,
    company_name ,
    job_posted_date,
    salary_year_avg,
    priority_lvl,
    updated_at 
)
select
    jpf.job_id as job_id,
    jpf.job_title_short as job_title_short,
    cd.name as company_name,
    jpf.job_posted_date as job_posted_date,
    jpf.salary_year_avg as salary_year_avg,
    r.priority_lvl as priority_lvl,
    CURRENT_timestamp
from job_postings_fact as jpf
left join company_dim as cd
 on jpf.company_id = cd.company_id
inner join priority_mart.priority_roles as r 
 on jpf.job_title_short = r.role_name
;

select '=== sample snapshot for priority mart ===' as info;

select 
    job_title_short,
    count(*) as job_count,
    min(priority_lvl) as priority_lvl,
    min(updated_at) as updated_at
from priority_mart.priority_jobs_snapshot
group by job_title_short
order by job_count desc;