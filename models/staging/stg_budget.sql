{{ config(materialized='view') }}

SELECT
    CAST(fiscal_year AS INT) AS fiscal_year,
    LOWER(TRIM(revenue_or_spending)) AS revenue_or_spending,
    NULLIF(TRIM(related_govt_unit), '') AS related_govt_unit,
    UPPER(NULLIF(TRIM(organization_group_code), '')) AS organization_group_code,
    NULLIF(TRIM(organization_group), '') AS organization_group,
    UPPER(NULLIF(TRIM(department_code), '')) AS department_code,
    NULLIF(TRIM(department), '') AS department,
    UPPER(NULLIF(TRIM(program_code), '')) AS program_code,
    NULLIF(TRIM(program), '') AS program,
    UPPER(NULLIF(TRIM(character_code), '')) AS character_code,
    NULLIF(TRIM(character), '') AS character,
    UPPER(NULLIF(TRIM(object_code), '')) AS object_code,
    NULLIF(TRIM(object), '') AS object,
    UPPER(NULLIF(TRIM(sub_object_code), '')) AS sub_object_code,
    NULLIF(TRIM(sub_object), '') AS sub_object,
    UPPER(NULLIF(TRIM(fund_type_code), '')) AS fund_type_code,
    NULLIF(TRIM(fund_type), '') AS fund_type,
    UPPER(NULLIF(TRIM(fund_code), '')) AS fund_code,
    NULLIF(TRIM(fund), '') AS fund,
    UPPER(NULLIF(TRIM(fund_category_code), '')) AS fund_category_code,
    NULLIF(TRIM(fund_category), '') AS fund_category,
    CAST(REPLACE(budget, ',', '') AS NUMBER(18, 2)) AS budget,
    TRY_TO_TIMESTAMP(data_as_of, 'YYYY/MM/DD HH:MI:SS PM') AS data_as_of,
    TRY_TO_TIMESTAMP(data_loaded_at, 'YYYY/MM/DD HH:MI:SS PM') AS data_loaded_at
FROM {{ source('sf_controller_raw', 'raw_budget') }}
WHERE LOWER(TRIM(revenue_or_spending)) IN ('spending', 'revenue')