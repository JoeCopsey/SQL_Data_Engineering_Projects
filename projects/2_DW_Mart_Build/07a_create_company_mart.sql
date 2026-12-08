-- .read 07a_create_company_mart.sql

-- Step 7 (bonus): create company mart

-- 1. drop/create schema
drop schema if exists company_mart cascade;
create schema company_mart;

-- 2. create tables
    -- dim_job_title            3
select '=== creating tables ===' as info;

create table company_mart.dim_job_title (
    job_title_id int primary key,
    job_title varchar
);
    -- dim_job_title_short      2
create table company_mart.dim_job_title_short (
    job_title_short_id int primary key,
    job_title_short varchar
);
    -- bridge_job_title         7
create table company_mart.bridge_job_title (
    job_title_short_id int,
    job_title_id int,
    primary key (job_title_short_id, job_title_id),
    foreign key (job_title_short_id) references company_mart.dim_job_title_short(job_title_short_id),
    foreign key (job_title_id) references company_mart.dim_job_title(job_title_id)    
);
-------------------------------------------------------------------
    -- dim_location             4
create table company_mart.dim_location (
    location_id int primary key,
    job_country varchar,
    job_location varchar
);
    -- dim_company              1
create table company_mart.dim_company (
    company_id int primary key,
    company_name varchar
);
    -- bridge_company_location  6
create table company_mart.bridge_company_location (
    company_id int,
    location_id int,
    primary key (company_id, location_id),
    foreign key (company_id) references company_mart.dim_company(company_id),
    foreign key (location_id) references company_mart.dim_location(location_id)
);
-------------------------------------------------------------------
    -- dim_date_month           5
create table company_mart.dim_date_month (
    month_start_date date primary key,
    year int,
    month int
);
-------------------------------------------------------------------
    -- fact_company_hiring_monthly  8
create table company_mart.fact_company_hiring_monthly (
    company_id int,
    job_title_short_id int,
    month_start_date date,
    job_country varchar ,
    postings_count int,
    median_salary_year double,
    min_salary_year double,
    max_salary_year double,
    remote_share double,
    health_insurance_share double,
    no_degree_mention_share double,
    primary key (company_id, job_title_short_id, month_start_date, job_country),
    foreign key (company_id) references company_mart.dim_company(company_id),
    foreign key (job_title_short_id) references company_mart.dim_job_title_short(job_title_short_id),
    foreign key (month_start_date) references company_mart.dim_date_month(month_start_date)
);
-------------------------------------------------------------------

select table_name
from information_schema.tables
where table_schema = 'company_mart';