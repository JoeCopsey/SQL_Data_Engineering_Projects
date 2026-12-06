-- arrays final example
-- build a flat skill table for co workers to access job titles, salary info and skills in one table

create or replace temp table job_skills_array as 
select 
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg,
    array_agg(
        sd.skills 
    ) as skills_array
from job_postings_fact as jpf 
left join skills_job_dim as sjd
    on jpf.job_id = sjd.job_id
left join skills_dim as sd
    on sjd.skill_id = sd.skill_id
group by 
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg
order by job_id
;

-- from data analysts perspective

with flat_skills as (
select 
    job_id,
    job_title_short,
    salary_year_avg,
    unnest(skills_array) as skill
from job_skills_array
)

select 
    skill,
    median(salary_year_avg) as median
from flat_skills
group by skill
order by median desc
limit 20
;

-- array of structs - final example
-- build a flat table and type table for co-workers to access job titles, salaries and skills and type in one

 create or replace temp table job_skills_array_struct as 
select 
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg,
    array_agg(
        struct_pack(
            skill_type := sd.type ,
            skill_name := sd.skills 
        )
    ) as skills_type
from job_postings_fact as jpf 
left join skills_job_dim as sjd
    on jpf.job_id = sjd.job_id
left join skills_dim as sd
    on sjd.skill_id = sd.skill_id
group by 
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg
order by job_id
--limit 20
;

-- analysts perspective: analyse the median salary per skill type

with flat_skills as (
    select  
        job_id,
        job_title_short,
        salary_year_avg,
        unnest(skills_type) ,
        unnest(skills_type).skill_type as skill_type,
        unnest(skills_type).skill_name as skill_name   
    from job_skills_array_struct
)

select 
    skill_type,
    median(salary_year_avg) as median_salary
from flat_skills
group by skill_type
order by median(salary_year_avg) desc
limit 20;
