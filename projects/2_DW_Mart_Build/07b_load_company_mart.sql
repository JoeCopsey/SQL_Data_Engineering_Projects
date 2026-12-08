-- .read 07b_load_company_mart.sql

-- Step 7 (bonus): create company mart

-- 3. load tables
    -- dim_job_title            3
select '=== building job title dimensions ===' as info;
insert into company_mart.dim_job_title (
    job_title_id,
    job_title
)
with dist_job_t as (
select distinct
    job_title
    --trim(job_title, '"! #🧱') as job_title
from main.job_postings_fact
)
select 
    row_number() over(order by job_title) as job_title_id,
    job_title 
from dist_job_t
where job_title is not null
;

    -- dim_job_title_short      2
insert into company_mart.dim_job_title_short (
    job_title_short_id,
    job_title_short
)
with dist_job_t as (
select distinct
    job_title_short
    --trim(job_title, '"! #🧱') as job_title
from main.job_postings_fact
)
select 
    row_number() over(order by job_title_short) as job_title_short_id,
    job_title_short 
from dist_job_t
order by job_title_short
;

    -- bridge_job_title         7
insert into company_mart.bridge_job_title (job_title_short_id, job_title_id)
select distinct 
    djts.job_title_short_id,
    djt.job_title_id
from main.job_postings_fact as jpf 
inner join company_mart.dim_job_title_short as djts
    on jpf.job_title_short = djts.job_title_short
inner join company_mart.dim_job_title as djt
    on djt.job_title = jpf.job_title
;

-------------------------------------------------------------------
    -- dim_location             4
select '=== building location dimensions ===' as info;
insert into company_mart.dim_location (
    location_id,
    job_country,
    job_location
)
with distinct_locations as (
select distinct
    job_country,
    job_location
from main.job_postings_fact
where 
    job_country is not NULL 
    and job_location is not null
)
select 
    row_number() over (order by job_country, job_location) as location_id,
    job_country,
    job_location
from distinct_locations
order by job_country, job_location
;

    -- dim_company              1
insert into company_mart.dim_company (
    company_id,
    company_name
)
select distinct 
    company_id,
    name as company_name
from main.company_dim
order by company_id;

    -- bridge_company_location  6
insert into company_mart.bridge_company_location (company_id, location_id)
select distinct 
    jpf.company_id,
    loc.location_id
from main.job_postings_fact as jpf
inner join company_mart.dim_location as loc
    on jpf.job_country = loc.job_country
    and jpf.job_location = loc.job_location
;

-------------------------------------------------------------------
    -- dim_date_month           5
select '=== building date dimension ===' as info;
insert into company_mart.dim_date_month (
    month_start_date,
    year,
    month
)
select distinct 
    date_trunc('month', job_posted_date) :: date as month_start_date,
    extract(year from job_posted_date) as year,
    extract (month from job_posted_date) as month
from main.job_postings_fact
order by date_trunc('month', job_posted_date);

------------------------------------------------------------------
    -- fact_company_hiring_monthly  8
select '=== building fact ===' as info;
insert into company_mart.fact_company_hiring_monthly (
    company_id, job_title_short_id, month_start_date, job_country, 
    postings_count ,
    median_salary_year ,
    min_salary_year ,
    max_salary_year ,
    remote_share ,
    health_insurance_share ,
    no_degree_mention_share 
)
with carry_table as (
select 
        --columns to carry over 
    jpf.company_id,
    djts.job_title_short_id,
    DATE_TRUNC('month', jpf.job_posted_date)::date as month_start_date,
    jpf.job_country,
    jpf.salary_year_avg,
        -- convert bools
    case 
        when jpf.job_work_from_home is TRUE then 1 else 0 end is_wfh,
    case 
        when jpf.job_health_insurance is TRUE then 1 else 0 end has_health,
    case 
        when jpf.job_no_degree_mention is true then 1 else 0 end mentions_no_deg
from main.job_postings_fact as jpf
inner join company_mart.dim_job_title_short as djts
    on djts.job_title_short = jpf.job_title_short
where job_country is not null
)

select 
    company_id, job_title_short_id, month_start_date, job_country,
    count (*) as postings_count,
    median(salary_year_avg) as median_salary_year,
    min(salary_year_avg) as min_salary_year,
    max(salary_year_avg) as max_salary_year,
    avg(is_wfh) as remote_share,
    avg(has_health) as health_insurance_share,
    avg(mentions_no_deg) AS no_degree_mention_share
from carry_table 
group by 
    company_id, job_title_short_id, month_start_date, job_country
;
-------------------------------------------------------------------
-- 4. Validations
    -- table lengths 
select '=== Validating ===' as info;

select 'dim_date_month' as table_name, count(*) as length from company_mart.dim_date_month
union all
select 'bridge_company_location', count(*) from company_mart.bridge_company_location
union all
select 'bridge_job_title', count(*) from company_mart.bridge_job_title
union all
select 'dim_company', count(*) from company_mart.dim_company
union all
select 'dim_job_title', count(*) from company_mart.dim_job_title
union all
select 'dim_job_title_short', count(*) from company_mart.dim_job_title_short
union all
select 'dim_location', count(*) from company_mart.dim_location
union all
select 'fact_company_hiring_monthly', count(*) from company_mart.fact_company_hiring_monthly
;

    -- sample data
SELECT '=== Company Dimension Sample ===' AS info;
SELECT * FROM company_mart.dim_company LIMIT 5;

SELECT '=== Job Title Short Dimension Sample ===' AS info;
SELECT * FROM company_mart.dim_job_title_short LIMIT 10;

SELECT '=== Job Title Dimension Sample ===' AS info;
SELECT * FROM company_mart.dim_job_title LIMIT 10;

SELECT '=== Location Dimension Sample ===' AS info;
SELECT * FROM company_mart.dim_location LIMIT 10;

SELECT '=== Date Month Dimension Sample ===' AS info;
SELECT * FROM company_mart.dim_date_month ORDER BY month_start_date DESC LIMIT 10;

SELECT '=== Company Location Bridge Sample ===' AS info;
select 
    bcl.company_id,
    dc.company_name,
    bcl.location_id,
    dl.job_country,
    dl.job_location
from company_mart.bridge_company_location as bcl
join company_mart.dim_company as dc 
    on bcl.company_id = dc.company_id
join company_mart.dim_location as dl 
    on dl.location_id = bcl.location_id
limit 10;

SELECT '=== Job Title Bridge Sample ===' AS info;
select 
    bjt.job_title_short_id,
    djts.job_title_short,
    bjt.job_title_id,
    djt.job_title
from company_mart.bridge_job_title as bjt
join company_mart.dim_job_title as djt
    on bjt.job_title_id = djt.job_title_id
join company_mart.dim_job_title_short as djts 
    on bjt.job_title_short_id = djts.job_title_short_id
limit 10;

SELECT '=== Company Hiring Fact Sample ===' AS info;
select 
    fact.company_id,
    dc.company_name,
    fact.job_title_short_id,
    djts.job_title_short,
    fact.month_start_date,
    fact.postings_count,
    fact.median_salary_year
from company_mart.fact_company_hiring_monthly as fact
join company_mart.dim_job_title_short as djts
    on fact.job_title_short_id = djts.job_title_short_id
join company_mart.dim_company as dc
    on dc.company_id = fact.company_id
order by fact.postings_count desc, fact.median_salary_year desc
limit 10;

select * from company_mart.dim_job_title;
