{{ config(materialized='table') }}

SELECT
    fund_type_code,
    fund_type,
    fund_code,
    fund,
    fund_category_code,
    fund_category
FROM {{ ref('int_fund_union') }}