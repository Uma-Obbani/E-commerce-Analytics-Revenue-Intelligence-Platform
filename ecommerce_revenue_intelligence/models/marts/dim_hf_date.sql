{{ config(materialized='table') }}

SELECT DISTINCT
    conversation_date AS date_day,
    EXTRACT(YEAR FROM conversation_date) AS year,
    EXTRACT(MONTH FROM conversation_date) AS month,
    EXTRACT(DAY FROM conversation_date) AS day,
    FORMAT_DATE('%A', conversation_date) AS day_name,
    FORMAT_DATE('%Y-%m', conversation_date) AS year_month

FROM {{ ref('stg_hf_conversions') }}

WHERE conversation_date IS NOT NULL