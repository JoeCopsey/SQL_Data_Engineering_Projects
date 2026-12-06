-- array intro
select ['Python','SQL','r'];


with skills as (
select 'Python' as skill
union all
select 'SQL'
union all 
select 'r'
),

skills_array as (
select array_agg(skill order by skill) as skills -- ordered alphabetically 
from skills
)

SELECT  
    skills[1] ,
    skills[2] ,
    skills[3] 

from skills_array
;

-- STRUCT intro

select {skill: 'Python', type: 'programming'} as skill_struct;


with skill_struct as (
select 
    struct_pack(
        skill := 'Python',
        type := 'programming'
    ) as s
)

select 
    s.skill,
    s.type
from skill_struct
;


with skill_table as (
select 'Python' as skills, 'programming' as types
union all
select 'SQL', 'query_language'
union all 
select 'r' , 'programming'
)

select 
    struct_pack(
        skill := skills,
        type := types
    )
from skill_table
;


--array of structs

select [
    { skill: 'python', type: 'programming' },
    { skill: 'SQL', type: 'query_language' },
    { skill: 'r', type: 'programming' }
] as skills_array_of_structs
;


with skill_table as (
select 'Python' as skills, 'programming' as types
union all
select 'SQL', 'query_language'
union all 
select 'r' , 'programming'
),

skills_arr_str as (
select 
    
    array_agg(
        struct_pack(
            skill := skills,
            type := types
        )
    order by skills) as arr
from skill_table
)

select 
    arr[1].skill,
    arr[3].type

from skills_arr_str
;



-- map intro
with skill_map as (
select 
    map {
        'skill': 'Python', 
        'type': 'programming'
    } as skill_type
)

select 
    skill_type['skill'],
    skill_type['type']
from skill_map
;


-- JSON intro

with raw_skill_json as (
select 
    '{"skill":"Python", "type":"programming"}'::JSON as skill_json
)

select 
     struct_pack(
        skill := json_extract_string(skill_json, '$.skill'),
        type := json_extract_string(skill_json, '$.type')
     )
from raw_skill_json
;


with raw_json as (
select 
    '[
    { "skill": "python", "type": "programming" },
    { "skill": "SQL", "type": "query_language" },
    { "skill": "r", "type": "programming" }
    ]':: JSON as skills_json
)

select 
    array_agg(
        struct_pack(
            skill := json_extract_string(e.value, '$.skill'),
            type := json_extract_string(e.value, '$.type')
        )
        order by json_extract_string(e.value, '$.type')
    ) as skills
from raw_json , json_each(skills_json) as e
;