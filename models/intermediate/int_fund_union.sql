{{ config(materialized='view') }}

WITH unioned AS (
    SELECT
        fund_type_code,
        fund_type,
        fund_code,
        fund,
        fund_category_code,
        fund_category
    FROM {{ ref('stg_budget') }}

    UNION ALL

    SELECT
        fund_type_code,
        fund_type,
        fund_code,
        fund,
        fund_category_code,
        fund_category
    FROM {{ ref('stg_spending_revenue') }}
)
SELECT
    fund_type_code,
    MAX(fund_type) AS fund_type,
    fund_code,
    MAX(fund) AS fund,
    fund_category_code,
    MAX(fund_category) AS fund_category
FROM unioned
GROUP BY
    fund_type_code,
    fund_code,
    fund_category_code