-- tests/assert_fct_totals_tie_back_to_raw.sql
-- Singular test: passes only when it returns 0 rows.
-- Proves final fact totals tie back to staging (which ties to raw row counts).
-- Compares SUM(budget) and SUM(actual) by fiscal_year + revenue_or_spending.
-- Tolerance: 0.01 for NUMBER(38,2) rounding. NULLs are ignored by SUM on both sides,
-- consistent with keeping missing budget/actual as NULL, not 0.

with staging_budget as (
    select fiscal_year, revenue_or_spending, sum(budget) as total_budget
    from {{ ref('stg_budget') }}
    group by fiscal_year, revenue_or_spending
),

staging_actual as (
    select fiscal_year, revenue_or_spending, sum(amount) as total_actual
    from {{ ref('stg_spending_revenue') }}
    group by fiscal_year, revenue_or_spending
),

expected as (
    select
        coalesce(b.fiscal_year, a.fiscal_year) as fiscal_year,
        coalesce(b.revenue_or_spending, a.revenue_or_spending) as revenue_or_spending,
        b.total_budget,
        a.total_actual
    from staging_budget b
    full outer join staging_actual a
        on b.fiscal_year = a.fiscal_year
       and b.revenue_or_spending = a.revenue_or_spending
),

actual as (
    select fiscal_year, revenue_or_spending,
           sum(budget) as total_budget,
           sum(actual) as total_actual
    from {{ ref('fct_budget_vs_actual') }}
    group by fiscal_year, revenue_or_spending
)

select
    coalesce(e.fiscal_year, a.fiscal_year) as fiscal_year,
    coalesce(e.revenue_or_spending, a.revenue_or_spending) as revenue_or_spending,
    e.total_budget as expected_budget,
    a.total_budget as fact_budget,
    e.total_actual as expected_actual,
    a.total_actual as fact_actual
from expected e
full outer join actual a
    on e.fiscal_year = a.fiscal_year
   and e.revenue_or_spending = a.revenue_or_spending
where abs(coalesce(e.total_budget, 0) - coalesce(a.total_budget, 0)) > 0.01
   or abs(coalesce(e.total_actual, 0) - coalesce(a.total_actual, 0)) > 0.01