{{ config(materialized='view') }}

WITH unioned AS (
    SELECT
        character_code,
        character,
        object_code,
        object,
        sub_object_code,
        sub_object
    FROM {{ ref('stg_budget') }}

    UNION ALL

    SELECT
        character_code,
        character,
        object_code,
        object,
        sub_object_code,
        sub_object
    FROM {{ ref('stg_spending_revenue') }}
)
SELECT
    character_code,
    MAX(character) AS character,
    object_code,
    MAX(object) AS object,
    sub_object_code,
    MAX(sub_object) AS sub_object
FROM unioned
GROUP BY
    character_code,
    object_code,
    sub_object_code