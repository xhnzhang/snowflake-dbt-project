{{ config(materialized='table') }}

SELECT
    fiscal_year,
    revenue_or_spending,
    SUM(budget) AS total_budget,
    SUM(actual) AS total_actual,
    SUM(actual) - SUM(budget) AS variance,
    CASE WHEN SUM(budget) IS NULL OR SUM(budget) = 0 THEN NULL
        ELSE ROUND(SUM(actual) / SUM(budget) * 100, 1)
    END AS percent_of_budget_used
FROM {{ ref('fct_budget_vs_actual') }}
WHERE fiscal_year BETWEEN 2023 AND 2026
GROUP BY 1, 2
ORDER BY 1, 2