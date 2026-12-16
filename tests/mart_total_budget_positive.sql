SELECT *
FROM {{ ref('mart_department_over_under_fy2026') }}
WHERE total_budget IS NULL
   OR total_budget <= 0