-- .read Lessons/1.24/1.24_priority_roles.sql

create or replace table staging.priority_roles (
    role_id int primary key,
    role_name varchar,
    priority_lvl int
);

insert into staging.priority_roles (role_id, role_name, priority_lvl)
values
    (1, 'Data Engineer', 1),
    (2, 'Senior Data Engineer', 2),
    (3, 'Software Engineer', 2)
;

Select * from staging.priority_roles;

