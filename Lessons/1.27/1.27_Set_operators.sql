-- .read Lessons/1.27/1.27_Set_operators.sql

select unnest([1,1,1,2])
except all
select unnest([1,3,1]);


create temp table jobs_2023 as 
select * exclude (job_id,job_posted_date)
from job_postings_fact
where extract(year from job_posted_date) = 2023;

select count(*) from jobs_2023;
-- 787356

create temp table jobs_2024 as 
select * exclude (job_id,job_posted_date)
from job_postings_fact
where extract(year from job_posted_date) = 2024;

select count(*) from jobs_2024;
--483959

-- which unique jobs posting in 2023 or 2024?
select * from jobs_2023
union 
select * from jobs_2024;
-- 1081500

-- which  jobs posting in 2023 or 2024 inc duplicates?
select * from jobs_2023
union all
select * from jobs_2024;
-- 1271315

-- which  jobs posting appeared in 2023 but not 2024?
select * from jobs_2023
except 
select * from jobs_2024;
-- 709716

-- which jobs postings appeared in 2023 but not 2024 and remain after subtracting matching 2024 postings?
select * from jobs_2023
except all
select * from jobs_2024;
-- 766152

-- which jobs posting appeared in 2023 and 2024?
select * from jobs_2023
intersect
select * from jobs_2024;
-- 18761

-- which jobs posting appeared in 2023 and 2024 preserving dups?
select * from jobs_2023
intersect all
select * from jobs_2024;
-- 21204




