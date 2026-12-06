-- .read Lessons/1.24/1.24_priority_jobs_snapshot.sql

-- CREATE TEMP TABLE
CREATE OR REPLACE TEMP TABLE src_priority_jobs AS 
select
    jpf.job_id as job_id,
    jpf.job_title_short as job_title_short,
    cd.name as company_name,
    jpf.job_posted_date as job_posted_date,
    jpf.salary_year_avg as salary_year_avg,
    r.priority_lvl as priority_lvl,
    CURRENT_timestamp as updated_at
from data_jobs.job_postings_fact as jpf
left join data_jobs.company_dim as cd
 on jpf.company_id = cd.company_id
inner join staging.priority_roles as r 
 on jpf.job_title_short = r.role_name;

-- UPDATE STATEMENT
UPDATE main.priority_jobs_snapshot as tgt
set 
    priority_lvl = src.priority_lvl,
    updated_at = src.updated_at
from src_priority_jobs as src
where 
    tgt.job_id = src.job_id 
    and tgt.priority_lvl IS DISTINCT FROM src.priority_lvl
;

-- INSERT STATEMENT
INSERT INTO main.priority_jobs_snapshot (
    job_id,
    job_title_short,
    company_name,
    job_posted_date,
    salary_year_avg,
    priority_lvl,
    updated_at
)
select
    src.job_id,
    src.job_title_short,
    src.company_name,
    src.job_posted_date,
    src.salary_year_avg,
    src.priority_lvl,
    src.updated_at
from 
    src_priority_jobs as src
where not exists (
    select 1
    from main.priority_jobs_snapshot as tgt
    where src.job_id = tgt.job_id
);

-- DELETE STATEMENT
delete from main.priority_jobs_snapshot as tgt
where not exists (
    select 1 
    from src_priority_jobs as src
    where src.job_id = tgt.job_id
);

-- CHECK IT WORKS
select 
    job_title_short,
    count(*) as job_count,
    min(priority_lvl) as priority_lvl,
    min(updated_at) as updated_at
from main.priority_jobs_snapshot
group by job_title_short
order by job_count desc;