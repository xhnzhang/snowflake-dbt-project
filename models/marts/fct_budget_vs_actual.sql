{{ config(materialized='table') }}

SELECT
    fiscal_year,
    organization_group_code,
    department_code,
    program_code,
    revenue_or_spending,
    budget,
    actual,
    variance,
    percent_of_budget_used,
    year_status
FROM {{ ref('int_budget_vs_actual_joined') }}