# Data Warehouse & Mart Build: Production ETL Pipeline
An end-to-end data engineering pipeline which takes raw .CSV files from Google Cloud Storage, transforming it into a star schema data warehouse. Data marts covering job priorities, skill demands and flat tables were then built - ready for downstream querying.

![Data Pipeline Architecture ](../../projects/images/2_1_Project2_Data_Pipeline.png)

## Executive Summary
- **Pipeline scope**: Built a complete **ETL pipeline** from raw .CSV files to star schema data warehouse to data marts
- **Data Modeling**: Designed a **star schema** with fact, dimension and bridge tables  
- **ETL development**: Implemented **extract, transform, load** processes with idempotent operations and data quality checks
- **Mart architecture**: Created **specialised data marts** (flat, skills, priority) with additive measures and incremental update patterns

## Problem & Context  

Data on job postings arrives and is stored in .CSV files in the cloud. Data analysts need structured information to query:
- Which skills are most in demand over time?
- What are hiring trends by company and location?
- How do salaries vary by role and skill?  

**Challenge**: Data teams need a single source of truth (a data warehouse) to enable consistent, reliable analysis across organisations. Additionally, specialised data marts optimised resources by pre-aggregating information relevant to different business units.  
**Solution**: End-to-End ETL pipeline that extracts cloud-stored data, normalises it and creates specialised data marts optimised for specific use cases i.e. flat queries, skill demand analysis, priority role tracking.

## Tech Stack
- **Database**: DuckDB (file-based OLAP database with GCS integration via `httpfs`)
- **Language**: SQL (DDL for schema design, DML for data loading and transformation)
- **Data Model**: Star schema (fact, dimension and bridge tables)
- **Development**: VS Code for script editing and terminal for DuckDB execution
- **Automation**: Master .SQL script ([`build_dw_marts.sql`](./build_dw_marts.sql)) for pipeline orchestration
- **Version Control**: Git/GitHub for branched main/development/feature version control 
- **Storage**: Google Cloud Storage for .CSV files. Database generated and stored both locally and remote in MotherDuck 

## Pipeline Architecture  
![Data Pipeline Architecture](../../projects/images/2_1_Project2_Data_Pipeline.png)  
Transform .CSV files into a normalised star schema data warehouse then build specialised analytical data marts ready for downstream use in applications such as: Tableau, Excel or Power BI.  
### Data Warehouse  
The data warehouse implements a star schema with `company_dim`, `skills_job_dim`, `skills_dim` and `job_postings_fact` tables.  

![Data Warehouse Schema](../../projects/images/1_2_Data_Warehouse.png)  
- **SQL files**:
  - [`01_create_tables_dw.sql`](./01_create_tables_dw.sql) defines the schema's 4 tables
  - [`02_load_schema_dw.sql`](./02_load_schema_dw.sql) extracts data from the CSV files to populate tables 
- **Purpose**: Source of truth for queries
- **Grain**: One row per job posting in `job_postings_fact`

### Flat Mart 

Denormalised table with all dimensions for adhoc queries.

![Flat Mart Schema](../../projects/images/2_3_Flat_Mart.png)  

- **SQL File**: [`03_create_flat_mart.sql`](./03_create_flat_mart.sql) creates and populates denormalised table 
- **Purpose**: Denormalised table for adhoc queries
- **Grain**: One row per job posting in `flat_mart` with dimension tables joined as text or arrays of structs

### Skills Mart 

Time-series skill demand analysis with additive measures.

![Skills Mart Schema](../../projects/images/2_4_Skills_Mart.png)  

- **SQL File**: [`04_create_skills_mart.sql`](./04_create_skills_mart.sql) builds time-series data mart skill demand mart 
- **Purpose**: Time-series analysis of skill demand over time
- **Grain**:  Aggregations of `skill_id + month_start_date + job_title_short` 
- **Key Features**: Aggregations are additive (counts/sums) for safe re-aggregation

### Priority Mart 

Priority role tracking with incremental updating capabilities using `MERGE` operations.

![Priority Mart Schema](../../projects/images/2_5_Priority_Mart.png)  

- **SQL Files**: 
  - [`05_create_priority_mart.sql`](./05_create_priority_mart.sql) creates the initial build of `priority_roles` and `priority_jobs_snapshot`
  - [`06_update_priority_mart.sql`](./06_update_priority_mart.sql) **incrementally updates** snapshot table using `TEMP TABLE` and `MERGE` (upsert pattern)
- **Purpose**: Track priority roles and job snapshots with incremental update capabilities
- **Grain**: One row per job title with priority and count information

### Company Mart (Extension)

Company hiring trends by role, location and month. I completed this supplementary part of the course - only referencing Luke's example script once or twice. The resulting scripts are far faster than his, by implementation of CTEs and window functions to assign a `PRIMARY KEY` instead of inequality self-joins. 

![Company Mart Schema](../../projects/images/2_7_Company_Mart.png)  

- **SQL Files**: 
  - [`07a_create_company_mart.sql`](./07a_create_company_mart.sql) creates the fact, dimension and bridging tables
  - [`07b_load_company_mart.sql`](./07b_load_company_mart.sql) populates tables with information, performs aggregations and final validations  
- **Purpose**: Track company hiring trends by role, location and month
- **Grain**: `company_id + job_title_short_id + job_country + month_start_date`
- **Key Features**: 
  - `PRIMARY KEY` formation for new IDs
  - Bridge tables to resolve many-to-many relations


## Data Engineering Skills Demonstrated  
### ETL Pipeline Development  
- **Extract**: Direct .CSV loading from Google Cloud Storage using DuckDB's `httpfs` extension
- **Transform**: Data denormalisation, type conversion (`CAST`, `DATE_TRUNC`, `EXTRACT`) and quality filtering
- **Incremental Updating**: `MERGE` operations for upsert patterns (`INSERT`, `UPDATE` and `DELETE` in a single statement) 
- **Orchestration**: Master SQL script [`build_dw_marts.sql`](./build_dw_marts.sql) for automated pipeline execution

### Dimensional Modeling

- **Star Schema Design**: Fact table (`job_postings_fact`) with dimension tables (`company_dim`, `skills_dim`)  
- **Bridge Tables**: Many-to-many relationship handling (`skills_job_dim`, `bridge_company_location`, `bridge_job_title`)  
- **Grain Definition**: Proper fact table granularity (skill+month, company+title+location+month)  
- **Additive Measures**: Counts and sums that can be safely re-aggregated at any level  
- **Surrogate Keys**: Sequential ID generation using CTEs   

### SQL Advanced Techniques

- **DDL Operations**: `CREATE TABLE`, `DROP TABLE`, `CREATE SCHEMA` for schema management  
- **DML Operations**: `INSERT INTO ... SELECT` with explicit column mapping from CSV sources  
- **DQL Operations**: for data validations 
- **MERGE Operations**: Incremental updates using `MERGE INTO` with `WHEN MATCHED`, `WHEN NOT MATCHED`, and `WHEN NOT MATCHED BY SOURCE` clauses for production-ready upsert patterns  
- **CTEs**: Common Table Expressions for complex transformations and boolean flag conversions  
- **Date Functions**: `DATE_TRUNC('month')`, `EXTRACT(quarter)` for temporal dimension creation  
- **Nested Functions**: `ARRAY_AGG()` and `STRUCT_PACK()` used in denormalisation
- **String Functions**: `||` for concatenation
- **Boolean Logic**: `CASE WHEN` conversions for aggregating flags (remote, health insurance, no degree)  

### Data Quality & Production Practices

- **Idempotency**: All scripts safely rerunnable without side effects  
- **Data Validation**: Verification queries at each pipeline step to ensure data integrity 
- **Type Safety**: Proper data type definitions (`VARCHAR`, `INTEGER`, `DOUBLE`, `BOOLEAN`, `TIMESTAMP`)  
- **Schema Organization**: Separate schemas (`flat_mart`, `skills_mart`, `priority_mart`, `company_mart`) for logical separation  
- **Error Handling**: Structured script execution with clear error messages and progress reporting  

