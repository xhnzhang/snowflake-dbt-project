# SF Controller — Budget vs Actuals

## For the Finance Manager — What This Does

This project compares **Budget** vs **Actual** spending and revenue for the City.

- **One row** = one fiscal year + one organization group + one department + one program + revenue or spending.
- **Budget** is what was planned. **Actual** is what was spent / received.
- **Variance** = Actual − Budget.
- **Percent of Budget Used** = Actual / Budget × 100, kept to 1 decimal.
    - 100% = on budget. 277% = spent 2.77x budget. 80% = spent 80% of budget.
- **Revenue and spending are kept separate.** They are never mixed.

### Which Departments Are Most Over / Under in FY2026?

FY2026 = July 1, 2025 to June 30, 2026. It is the most recent complete fiscal year.
FY2027 is partial, so it is not used for the ranking.

See `MART_DEPARTMENT_OVER_UNDER_FY2026` — Top 5 over + Top 5 under by Percent of Budget Used, spending only, budget > 0 only.

**Important — HSS and RET are not real overspend:**

- **HSS — Health Service System:** Medical Benefits Trust Fund has budget $0 but actual ~$1.26B. It is a trust-fund pass-through, not a department overspend.
- **RET — Retirement:** Retirement Trust Fund has budget ~$103M but actual ~$2.23B. Same reason.

We keep them in the table with a note, we do not delete them, so totals still tie back to raw.

### What We Found in the Data

1. **413 spending rows have no program code in source.** We label them `UNKNOWN / No Program Assigned` so the amount is not lost.
2. **Negative budget / amount are valid.** They are adjustments / refunds, not errors.
3. **Budget covers 383 programs, spending covers 605 programs** because spending covers more years.

### How to Read the Tables

- `STG_BUDGET` / `STG_SPENDING_REVENUE` — Cleaned staging. Types fixed, commas removed from amounts, blank codes set to NULL.
- `FCT_BUDGET_VS_ACTUAL` — One fact table, full history kept for audit. Use this for any analysis.
- `DIM_ORGANIZATION` / `DIM_ACCOUNT` / `DIM_FUND` — Same dimensions for both budget and actual, so you can roll up Organization Group → Department → Program.
- `MART_BUDGET_VS_ACTUAL_YEARLY` — FY2023–FY2026 yearly totals, spending and revenue separate.
- `MART_DEPARTMENT_OVER_UNDER_FY2026` — FY2026 Top 5 over / under.

### How We Prove Totals Tie Back

`dbt build` runs all tests:

- `STG_BUDGET` only keeps `revenue_or_spending = 'budget'`.
- `STG_SPENDING_REVENUE` only keeps `spending` / `revenue`.
- `FCT_BUDGET_VS_ACTUAL` keeps budget-only and actual-only rows with a FULL OUTER JOIN, so nothing is dropped.
- `MART_DEPARTMENT_OVER_UNDER_FY2026` only keeps `total_budget > 0`, so Percent is always valid.
- Row counts and `SUM(budget)` / `SUM(actual)` in the fact tie back to raw: Budget 412,858 rows, Spending/Revenue 782,776 rows.

## For the Engineer — How to Run

```bash
uv run dbt deps
uv run dbt build