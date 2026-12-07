-- .read projects/2_DW_Mart_Build/03_create_flat_mart.sql
-- step 3: create flat mart table

drop table if exists flat_mart.job_postings;

drop schema if exists flat_mart CASCADE; 
create schema flat_mart;

select '=== Loading flat_mart.job_postings table ===' as info;
create table flat_mart.job_postings as 
select 
    -- fact table fields
    jpf.job_id,
    --jpf.company_id,
    jpf.job_title_short ,
    jpf.job_title ,
    jpf.job_location ,
    jpf.job_via ,
    jpf.job_schedule_type ,
    jpf.job_work_from_home ,
    jpf.search_location ,
    jpf.job_posted_date ,
    jpf.job_no_degree_mention ,
    jpf.job_health_insurance ,
    jpf.job_country ,
    jpf.salary_rate ,
    jpf.salary_year_avg ,
    -- company table fields
    cd.company_id,
    cd.name as company_name,
    -- skills array of structs
    array_agg(
        struct_pack(
            type := sd.type,
            name := sd.skills
        )
    ) as skills_types

from job_postings_fact as jpf
left join company_dim as cd
    on cd.company_id = jpf.company_id
left join skills_job_dim as sjd 
    on sjd.job_id = jpf.job_id
left join skills_dim as sd 
    on sd.skill_id = sjd.skill_id
group by 
     jpf.job_id,
    --jpf.company_id,
    jpf.job_title_short ,
    jpf.job_title ,
    jpf.job_location ,
    jpf.job_via ,
    jpf.job_schedule_type ,
    jpf.job_work_from_home ,
    jpf.search_location ,
    jpf.job_posted_date ,
    jpf.job_no_degree_mention ,
    jpf.job_health_insurance ,
    jpf.job_country ,
    jpf.salary_rate ,
    jpf.salary_year_avg ,
    -- company table
    cd.company_id,
    cd.name 
;

select 'flat mart job postings' as table_name, count(*) as count from flat_mart.job_postings;

select '=== flat_mart.job_postings sample ===' as info;
select * from flat_mart.job_postings 
limit 10;