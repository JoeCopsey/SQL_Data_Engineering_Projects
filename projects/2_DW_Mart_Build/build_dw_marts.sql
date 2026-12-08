-- .read build_dw_marts.sql
-- duckdb dw_marts.duckdb -c ".read build_dw_marts.sql"

-- 1 create star schema tables of DW
.read 01_create_tables_dw.sql 

-- 2 load data into tables
.read 02_load_schema_dw.sql

-- 3 make flat_mart schema and table
.read 03_create_flat_mart.sql

-- 4  create skills demand mart
.read 04_create_skills_mart.sql

-- 5 build priority roles and priority jobs snapshot
.read 05_create_priority_mart.sql

-- 6 update priority roles and merge with snapshot
.read 06_update_priority_mart.sql

-- 7 (bonus) build company mart 
.read 07a_create_company_mart.sql
.read 07b_load_company_mart.sql
