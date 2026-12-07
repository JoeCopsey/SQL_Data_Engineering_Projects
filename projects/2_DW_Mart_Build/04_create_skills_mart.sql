-- .read 04_create_skills_mart.sql

-- step 4: create skills demand mart (dimensional mart)
-- run after step 3
-- focuses on skills demand over time with clean additive measures

--drop exisiting schema
drop schema if exists skills_mart CASCADE;
create schema skills_mart;

-- create dimension tables
    -- dim_skills

select '=== loading skills_mart.dim_skills ===' as info;

create table skills_mart.dim_skills (
    skill_id int primary key,
    skills varchar,
    type varchar
);

insert into skills_mart.dim_skills (skill_id, skills, type) 
select
    skill_id,
    skills,
    type
from skills_dim;

    -- dim_date_month
select '=== loading skills_mart.dim_date_month ===' as info;

create table skills_mart.dim_date_month (
    month_start_date date primary key,
    year int,
    month int,
    quarter int,
    quarter_name varchar ,
    year_quarter varchar
);

insert into skills_mart.dim_date_month (month_start_date, year, month, quarter, quarter_name, year_quarter)
select distinct
    date_trunc ('month', job_posted_date) :: DATE as month_start_date,
    extract (year from job_posted_date) as year,
    extract (month from job_posted_date) as month,
    extract (quarter from job_posted_date) as quarter,
    'Q-' || extract (quarter from job_posted_date)::varchar as quarter_name,
    extract (year from job_posted_date)::varchar || '-Q'|| extract (quarter from job_posted_date)::varchar as year_quarter
from job_postings_fact
order by month_start_date
;

-- build fact table
select '=== loading skills_mart.fact_skill_demand_monthly ===' as info;

create table skills_mart.fact_skill_demand_monthly (
    skill_id int,
    month_start_date date, 
    job_title_short varchar,
    post_count int,
    remote_count int,
    count_has_health int ,
    count_mention_degree int,
    primary key (skill_id, month_start_date, job_title_short),
    foreign key (skill_id) references skills_mart.dim_skills(skill_id),
    foreign key (month_start_date) references skills_mart.dim_date_month(month_start_date)
);


insert into skills_mart.fact_skill_demand_monthly (
    skill_id ,
    month_start_date , 
    job_title_short ,
    post_count ,
    remote_count ,
    count_has_health  ,
    count_mention_degree
)

with job_postings_prep as (
    select 
        sjd.skill_id,
        date_trunc ('month', jpf.job_posted_date) :: DATE as month_start_date,
        jpf.job_title_short,
        -- convert booleans
        case 
            when jpf.job_work_from_home = TRUE then 1 else 0
        end as is_remote,
        case 
            when jpf.job_health_insurance = TRUE then 1 else 0
        end as has_health_insurance,
        case 
            when jpf.job_no_degree_mention = TRUE then 1 else 0
        end as no_degree_mention
    from job_postings_fact as jpf
    inner join skills_job_dim as sjd
        on jpf.job_id = sjd.job_id
    )

select 
    skill_id,
    month_start_date, 
    job_title_short,
    count(*) as post_count,
    sum(is_remote) as remote_count,
    sum(has_health_insurance) as count_has_health,
    sum(no_degree_mention) as count_mention_degree
from job_postings_prep
group by    
    skill_id,
    month_start_date,
    job_title_short
order by
    skill_id,
    month_start_date,
    job_title_short
;


-- validations

select 'dim_skills' as table_name, count(*) as length from skills_mart.dim_skills 
union all
select 'dim_date_month', count(*) from skills_mart.dim_date_month 
union all
select 'fact_skill_demand_monthly', count(*) from skills_mart.fact_skill_demand_monthly ;

select '=== skills_mart.dim_skills sample ===' as info;
select * from skills_mart.dim_skills limit 5;
select '=== skills_mart.dim_date_month sample ===' as info;
select * from skills_mart.dim_date_month limit 5;
select '=== skills_mart.fact_skill_demand_monthly sample ===' as info;
select * from skills_mart.fact_skill_demand_monthly limit 5;
