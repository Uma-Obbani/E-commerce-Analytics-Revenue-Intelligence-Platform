{{ config(materialized='table') }}

SELECT DISTINCT
    customer_id,
    customer_name,
    country,
    language,
    registration_date,
    subscription_status

FROM {{ ref('stg_hf_customers') }}
WHERE customer_id IS NOT NULL