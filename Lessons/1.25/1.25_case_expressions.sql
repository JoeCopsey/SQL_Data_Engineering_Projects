-- .read Lessons/1.25/1.25_case_expressions.sql

-- Bucket Salaries
-- < 25 = 'Low'
-- 25-50 = 'Medium'
-- > 50 = 'High'
select 
    job_title_short,
    salary_hour_avg,
    case 
        when salary_hour_avg <25 then 'Low'
        When salary_hour_avg <50 then 'Medium'
        else 'High'
    end as salary_category
from job_postings_fact
where salary_hour_avg is not null
limit 20;

-- Handling missing values (NULLs)
select 
    job_title_short,
    salary_hour_avg,
    case 
        when salary_hour_avg is null then 'Missing'
        when salary_hour_avg <25 then 'Low'
        When salary_hour_avg <50 then 'Medium'
        else 'High'
    end as salary_category
from job_postings_fact
--where salary_hour_avg is not null
limit 20;

-- Classifying categorical values
SELECT 
    job_title,
    job_title_short,
    case 
        when job_title like '%Data%' then
            case 
                when job_title like '%Scientist%' then 'Data Scientist'
                when job_title like '%Engineer%' then 'Data Engineer'
                when job_title like '%Analyst%' then 'Data analyst'
                else 'typo or case'
            end
        else 'Not Data'    
    end job_category
from job_postings_fact
order by random()
limit 20;

-- Conditional aggregations
-- median salaries for different buckets
SELECT job_title_short,
    count(*) as total_posts,
    median(
        case
            when salary_year_avg <100_000 then salary_year_avg
        end 
    ) as median_low_sal,
    median(
        case
            when salary_year_avg >= 100_000 then salary_year_avg
        end 
    ) as median_high_sal
from job_postings_fact
where salary_year_avg is not null
group by job_title_short
limit 15;

-- Conditional calculations
-- compute standardised salary using yearly salary and adjusted hourly
-- Bucket Salaries
    -- < 75 = 'Low'
    -- 75-150 = 'Medium'
    -- > 150 = 'High'
WITH salaries as (
    SELECT 
        job_title_short,
        salary_hour_avg,
        salary_year_avg,
        case
            when salary_year_avg is not null then salary_year_avg
            when salary_hour_avg is not null then salary_hour_avg*2080
            else NULL
        end as standardised_salary

    from job_postings_fact
    where salary_hour_avg is not null or salary_year_avg is not null
)    
    
select *,
    case
        when  standardised_salary <75000 then 'Low'
        when  standardised_salary <150000 then 'Medium'
        else 'High'
        --when  standardised_salary >150000 then 'Low'
    end as salary_bucket
from salaries  
limit 20;

