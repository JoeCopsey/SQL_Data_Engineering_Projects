select replace('text','x','1');



SELECT 
    job_title,
    job_title_short,
    case 
        when lower(job_title) like '%data%' then
            case 
                when lower(job_title) like '%scientist%' then 'Data Scientist'
                when lower(job_title) like '%engineer%' then 'Data Engineer'
                when lower(job_title) like '%analyst%' then 'Data analyst'
                else 'typo '
            end
        else 'Not Data'    
    end job_category
from job_postings_fact
order by random()
limit 20;

SELECT 
    nullif(salary_year_avg,0),
    nullif(salary_hour_avg,0)
from job_postings_fact
where salary_hour_avg is not null or salary_year_avg is not null
limit 20;

select 
    salary_hour_avg,
    salary_year_avg,
    coalesce(salary_hour_avg*2080,salary_year_avg) as salary 
from job_postings_fact
where salary is not null
order by random()
limit 40;


--
WITH salaries as (
    SELECT 
        job_title_short,
        salary_hour_avg,
        salary_year_avg,
        coalesce(salary_hour_avg*2080,salary_year_avg)

    from job_postings_fact
    where salary_hour_avg is not null or salary_year_avg is not null
)    
    
select 
    job_title_short,
    salary_hour_avg,
    salary_year_avg,
    coalesce(salary_hour_avg*2080,salary_year_avg) as salary,
    case
        when  coalesce(salary_hour_avg*2080,salary_year_avg) is null then 'Missing'
        when  coalesce(salary_hour_avg*2080,salary_year_avg) <75000 then 'Low'
        when  coalesce(salary_hour_avg*2080,salary_year_avg) <150000 then 'Medium'
        else 'High'
    end as salary_bucket
from job_postings_fact  
--where salary_hour_avg is not null or salary_year_avg is not null
order by random()
limit 20;
