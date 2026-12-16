{{ config(materialized='view') }}

WITH budget_agg AS (
    SELECT
        fiscal_year,
        organization_group_code,
        department_code,
        COALESCE(program_code, 'UNKNOWN') AS program_code,
        revenue_or_spending,
        SUM(budget) AS budget
    FROM {{ ref('stg_budget') }}
    GROUP BY 1, 2, 3, 4, 5
),
actual_agg AS (
    SELECT
        fiscal_year,
        organization_group_code,
        department_code,
        COALESCE(program_code, 'UNKNOWN') AS program_code,
        revenue_or_spending,
        SUM(amount) AS actual
    FROM {{ ref('stg_spending_revenue') }}
    GROUP BY 1, 2, 3, 4, 5
),
joined AS (
    SELECT
        COALESCE(b.fiscal_year, a.fiscal_year) AS fiscal_year,
        COALESCE(b.organization_group_code, a.organization_group_code) AS organization_group_code,
        COALESCE(b.department_code, a.department_code) AS department_code,
        COALESCE(b.program_code, a.program_code) AS program_code,
        COALESCE(b.revenue_or_spending, a.revenue_or_spending) AS revenue_or_spending,
        b.budget AS budget,
        a.actual AS actual,
        CASE
            WHEN b.fiscal_year IS NOT NULL AND a.fiscal_year IS NOT NULL THEN 'both'
            WHEN b.fiscal_year IS NOT NULL THEN 'budget_only'
            ELSE 'actual_only'
        END AS year_status
    FROM budget_agg b
    FULL OUTER JOIN actual_agg a
        ON b.fiscal_year = a.fiscal_year
       AND b.organization_group_code = a.organization_group_code
       AND b.department_code = a.department_code
       AND b.program_code = a.program_code
       AND b.revenue_or_spending = a.revenue_or_spending
)
SELECT
    fiscal_year,
    organization_group_code,
    department_code,
    program_code,
    revenue_or_spending,
    budget,
    actual,
    actual - budget AS variance,
    CASE WHEN budget IS NULL OR budget = 0 OR actual IS NULL THEN NULL
         ELSE ROUND(actual / budget * 100, 1)
    END AS percent_of_budget_used,
    year_status
FROM joined