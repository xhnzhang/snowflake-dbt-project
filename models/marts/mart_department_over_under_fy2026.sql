WITH dept_agg AS (
    SELECT
        f.organization_group_code,
        MAX(d.organization_group) AS organization_group,
        f.department_code,
        MAX(d.department) AS department,
        SUM(f.budget) AS total_budget,
        SUM(f.actual) AS total_actual
    FROM {{ ref('fct_budget_vs_actual') }} f
    LEFT JOIN {{ ref('dim_organization') }} d
        ON f.organization_group_code = d.organization_group_code
       AND f.department_code = d.department_code
       AND f.program_code = d.program_code
    WHERE f.fiscal_year = 2026
      AND f.revenue_or_spending = 'spending'
    GROUP BY
        f.organization_group_code,
        f.department_code
),
ranked AS (
    SELECT
        organization_group_code,
        organization_group,
        department_code,
        department,
        total_budget,
        total_actual,
        total_actual - total_budget AS variance,
        ROUND(total_actual / total_budget * 100, 1) AS percent_of_budget_used,
        RANK() OVER (ORDER BY total_actual / total_budget DESC) AS rank_over,
        RANK() OVER (ORDER BY total_actual / total_budget ASC) AS rank_under
    FROM dept_agg
    WHERE total_budget IS NOT NULL
      AND total_budget > 0
      AND total_actual IS NOT NULL
)
SELECT
    organization_group_code,
    organization_group,
    department_code,
    department,
    total_budget,
    total_actual,
    variance,
    percent_of_budget_used,
    CASE
        WHEN rank_over <= 5 THEN 'most_over'
        WHEN rank_under <= 5 THEN 'most_under'
    END AS over_under_flag,
    CASE
        WHEN department_code IN ('HSS', 'RET') THEN 'Trust fund pass-through - budget not comparable'
        ELSE NULL
    END AS note,
    rank_over,
    rank_under
FROM ranked
WHERE rank_over <= 5
   OR rank_under <= 5
ORDER BY percent_of_budget_used DESC