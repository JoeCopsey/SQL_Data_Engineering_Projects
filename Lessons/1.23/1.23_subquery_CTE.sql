USE data_jobs;

-- Subquery
SELECT *
FROM (
    select * 
    from job_postings_fact
    where salary_hour_avg is not null 
    or salary_year_avg is not null
) as valid_salaries
limit 10;

--CTE
with valid_salaries as (
    select * 
    from job_postings_fact
    where salary_hour_avg is not null 
    or salary_year_avg is not null
)

select * from valid_salaries;

-- ####### Subquery ######
-- scenario 1: Subquery in SELECT 
-- task: show each job's salary next to overall market median

Select 
    job_id,
    job_title_short,
    salary_year_avg,
    ( -- find the overall market median and have as a reference result
        SELECT median(salary_year_avg)
        from job_postings_fact
    ) AS market_median
from job_postings_fact
where salary_year_avg is not null
limit 20;

-- Scenario 2: use subquery in from too
-- show only remote jobs before aggregating to determine remote median salary per job

Select 
    --job_id,
    job_title_short,
    median(salary_year_avg) as median_salary,
    ( 
        SELECT median(salary_year_avg)
        from job_postings_fact
        where job_work_from_home = TRUE  -- added so that comparison is fairer
    ) AS market_median
from ( -- ensures only median value is taken for remote working
    select  
        job_title_short,
        salary_year_avg
    from job_postings_fact
    where job_work_from_home = TRUE
) as clean_jobs
where salary_year_avg is not null -- not necessary as median removes nulls
group by job_title_short
limit 20;

-- Scenario 3: subquery in having clause
-- keep only job titles where median salary is over the market median

Select 
    --job_id,
    job_title_short,
    median(salary_year_avg) as median_salary,
    ( 
        SELECT median(salary_year_avg)
        from job_postings_fact
        where job_work_from_home = TRUE  
    ) AS market_median
from ( 
    select  
        job_title_short,
        salary_year_avg
    from job_postings_fact
    where job_work_from_home = TRUE
) as clean_jobs
group by job_title_short
having median(salary_year_avg) >= ( -- redefine the market median
    SELECT median(salary_year_avg)
    from job_postings_fact
    where job_work_from_home = TRUE 
)
limit 20;


-- ####### CTE ######
-- compare how much more remote roles pay c.f. onsite roles for each job title
-- use a CTE to calculate median salary by title and work arrangement then compare

with title_median as (
    select 
        job_title_short,
        job_work_from_home,
        median(salary_year_avg)::int  as median_salary
    FROM job_postings_fact
    where job_country in ['United Kingdom','Ireland']
    group by job_title_short, job_work_from_home
),

remote as (
    select 
        job_title_short,
        median_salary
    from title_median 
    where job_work_from_home = TRUE
),

office as (
    select 
        job_title_short,
        median_salary
    from title_median 
    where job_work_from_home = false
),

compare as (
    select 
        r.job_title_short,
        r.median_salary as remote_salary,
        o.median_salary as office_salary,
        r.median_salary - o.median_salary as remote_premium
    from remote r 
    inner join office o
    on r.job_title_short = o.job_title_short
)

select * from compare
order by remote_premium desc;









