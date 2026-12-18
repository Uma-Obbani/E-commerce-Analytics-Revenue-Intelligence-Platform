{{ config(materialized='view') }}

SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_name) AS customer_name,
    UPPER(TRIM(country)) AS country,
    LOWER(TRIM(language)) AS language,
    CAST(registration_date AS DATE) AS registration_date,
    LOWER(TRIM(subscription_status)) AS subscription_status

FROM {{ source('raw_ecommerce', 'hef_customers') }}

WHERE customer_id IS NOT NULL