--
-- step 6: mart update priority roles mart
    -- update data engineer to 1 priority
    -- add data scientist as level 2

-- updating the priority_roles table
select '=== updating priority_roles ===' as info;

update priority_mart.priority_roles 
set priority_lvl = 1
where role_name = 'Data Engineer';

insert into priority_mart.priority_roles (role_id, role_name, priority_lvl)
values
    (5, 'Data Scientist', 2);

select * from priority_mart.priority_roles ;

-- merging with the snapshot

-- CREATE TEMP TABLE
select '=== creating temp source table for priority mart ===' as info;

CREATE OR REPLACE TEMP TABLE src_priority_jobs AS 
select
    jpf.job_id as job_id,
    jpf.job_title_short as job_title_short,
    cd.name as company_name,
    jpf.job_posted_date as job_posted_date,
    jpf.salary_year_avg as salary_year_avg,
    r.priority_lvl as priority_lvl,
    CURRENT_timestamp as updated_at
from job_postings_fact as jpf
left join company_dim as cd
 on jpf.company_id = cd.company_id
inner join priority_mart.priority_roles as r 
 on jpf.job_title_short = r.role_name;

 -- MERGE statement
 select '=== batch updating priority mart snapshot ===' as info;

MERGE INTO priority_mart.priority_jobs_snapshot as tgt
using src_priority_jobs as src
on tgt.job_id = src.job_id

    -- UPDATE
WHEN MATCHED    
    and tgt.priority_lvl IS DISTINCT FROM src.priority_lvl
THEN 
    update  set
        priority_lvl = src.priority_lvl,
        updated_at = src.updated_at

    -- INSERT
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

    -- DELETE
WHEN NOT MATCHED BY SOURCE THEN DELETE;

 
-- CHECK IT WORKS
select '=== final check query ===' as info;

select 
    job_title_short,
    count(*) as job_count,
    min(priority_lvl) as priority_lvl,
    min(updated_at) as updated_at
from priority_mart.priority_jobs_snapshot
group by job_title_short
order by job_count desc;
