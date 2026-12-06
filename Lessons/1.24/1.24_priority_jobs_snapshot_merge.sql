-- .read Lessons/1.24/1.24_priority_jobs_snapshot_merge.sql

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

 -- MERGE statement
MERGE INTO main.priority_jobs_snapshot as tgt
using src_priority_jobs as src
on tgt.job_id = src.job_id

--      UPDATE
WHEN MATCHED    
    and tgt.priority_lvl IS DISTINCT FROM src.priority_lvl
THEN 
    update  set
        priority_lvl = src.priority_lvl,
        updated_at = src.updated_at

--      INSERT
WHEN NOT MATCHED then 
    INSERT  (
        job_id,
        job_title_short,
        company_name,
        job_posted_date,
        salary_year_avg,
        priority_lvl,
        updated_at
    )
    VALUES (
        src.job_id,
        src.job_title_short,
        src.company_name,
        src.job_posted_date,
        src.salary_year_avg,
        src.priority_lvl,
        src.updated_at
    )

--      DELETE
WHEN NOT MATCHED BY SOURCE THEN DELETE;

 
-- CHECK IT WORKS
select 
    job_title_short,
    count(*) as job_count,
    min(priority_lvl) as priority_lvl,
    min(updated_at) as updated_at
from main.priority_jobs_snapshot
group by job_title_short
order by job_count desc;