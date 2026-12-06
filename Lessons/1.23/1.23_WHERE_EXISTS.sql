

SELECT * 
from range(10) as src(key);

SELECT * 
from range(9) as tgt(key);


SELECT * 
from range(10) as src(key)
where not exists(
    select 
    from range(9) as tgt(key)
    where src.key = tgt.key
);


-- Identify job postings that have no associated skills before loading into a data mart

select * 
from job_postings_fact
order by job_id
limit 10;

select * 
from skills_job_dim
order by job_id
limit 40;

select * 
from job_postings_fact as tgt
where not exists (
    select 1
    from skills_job_dim as src
    where src.job_id = tgt.job_id
)
order by job_id
limit 10;


