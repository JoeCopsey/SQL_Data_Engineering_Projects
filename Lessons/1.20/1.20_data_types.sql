select 
    table_name,
    column_name,
    data_type
from information_schema.columns
where table_catalog = 'data_jobs'
    and table_name = 'job_postings_fact'
;

describe job_postings_fact;


select 123, cast(123 as varchar);

SELECT 
    job_id,
    job_work_from_home,
    job_posted_date,
    salary_year_avg
from job_postings_fact
where salary_year_avg is not null
limit 10;


SELECT 
    cast(job_id as varchar) || '-' ||
    cast(company_id as varchar) as job_company_id,
    cast(job_work_from_home as int) as job_work_from_home,
    cast(job_posted_date as date) as job_posted_date,
    cast(salary_year_avg as decimal(10,0)) as salary_year_avg
from job_postings_fact
where salary_year_avg is not null
limit 10;

SELECT 
    job_id::varchar || '-' ||
    company_id::varchar as job_company_id,
    job_work_from_home::int as job_work_from_home,
    job_posted_date :: date as job_posted_date,
    salary_year_avg::decimal(10,0) as salary_year_avg
from job_postings_fact
where salary_year_avg is not null
limit 10;