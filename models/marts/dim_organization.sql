{{ config(materialized='table') }}

SELECT
    organization_group_code,
    organization_group,
    department_code,
    department,
    program_code,
    program
FROM {{ ref('int_organization_union') }}