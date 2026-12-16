{{ config(materialized='view') }}

WITH unioned AS (
    SELECT
        organization_group_code,
        organization_group,
        department_code,
        department,
        COALESCE(program_code, 'UNKNOWN') AS program_code,
        COALESCE(program, 'No Program Assigned') AS program
    FROM {{ ref('stg_budget') }}

    UNION ALL

    SELECT
        organization_group_code,
        organization_group,
        department_code,
        department,
        COALESCE(program_code, 'UNKNOWN') AS program_code,
        COALESCE(program, 'No Program Assigned') AS program
    FROM {{ ref('stg_spending_revenue') }}
)
SELECT
    organization_group_code,
    MAX(organization_group) AS organization_group,
    department_code,
    MAX(department) AS department,
    program_code,
    MAX(program) AS program
FROM unioned
GROUP BY
    organization_group_code,
    department_code,
    program_code