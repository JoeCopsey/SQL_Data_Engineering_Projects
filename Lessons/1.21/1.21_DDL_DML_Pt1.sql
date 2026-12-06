-- .read Lessons/1.21/1.21_DDL_DML_Pt1.sql

use data_jobs;

drop DATABASE if exists jobs_mart;

CREATE DATABASE if not exists jobs_mart;

show DATABASEs;

select *
from information_schema.schemata
;

use jobs_mart;

create schema if not exists jobs_mart.staging;

--drop schema if exists staging;

CREATE TABLE IF NOT EXISTS staging.preferred_roles (
    role_id integer primary key,
    role_name varchar

);

--describe
select table_catalog, table_schema, table_name
from information_schema.tables
where table_catalog = 'jobs_mart';

insert into staging.preferred_roles (role_id, role_name)
values
    (1, 'Data Engineer'),
    (2, 'Senior Data Engineer'),
    (3, 'Software Engineer');


select * from staging.preferred_roles;

ALTER TABLE staging.preferred_roles
ADD COLUMN preferred_role boolean;

select * from staging.preferred_roles;

update staging.preferred_roles
set preferred_role =
    case when role_name like '%ata E%' then TRUE
    else False end
;
/*
update staging.preferred_roles
set preferred_role = FALSE
where role_name not like '%ata E%';
*/
select * from staging.preferred_roles;

alter table staging.preferred_roles
rename to priority_roles;

alter table staging.priority_roles
rename column preferred_role to priority_lvl;

alter table staging.priority_roles
alter column priority_lvl type integer;

select * from staging.priority_roles;

update staging.priority_roles 
set priority_lvl = 3 
where role_id = 3;

select * from staging.priority_roles;

