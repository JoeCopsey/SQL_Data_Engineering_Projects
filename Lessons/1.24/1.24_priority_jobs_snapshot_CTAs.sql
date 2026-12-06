-- .read Lessons/1.24/1.24_priority_jobs_snapshot_CTAs.sql

-- CTAs for creating table
CREATE OR REPLACE table main.priority_jobs_snapshot as
SELECT 
    jpf.job_id,
    jpf.job_title_short,
    cd.name as company_name,
    jpf. job_posted_date,
    jpf.salary_year_avg,
    r.priority_lvl,
    CURRENT_timestamp as updated_at
FROM 
    data_jobs.job_postings_fact as jpf
left join data_jobs.company_dim as cd
    on jpf.company_id = cd.company_id
inner join staging.priority_roles as r 
    on jpf.job_title_short = r.role_name;


-- CHECK IT WORKS
select 
    job_title_short,
    count(*) as job_count,
    min(priority_lvl) as priority_lvl,
    min(updated_at) as updated_at
from main.priority_jobs_snapshot
group by job_title_short
order by job_count desc;