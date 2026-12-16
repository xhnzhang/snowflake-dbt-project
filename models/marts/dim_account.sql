{{ config(materialized='table') }}

SELECT
    character_code,
    character,
    object_code,
    object,
    sub_object_code,
    sub_object
FROM {{ ref('int_account_union') }}