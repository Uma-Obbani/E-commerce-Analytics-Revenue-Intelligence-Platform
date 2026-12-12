
{{ config(materialized='table') }}

SELECT
    {{ dbt_utils.generate_surrogate_key(['customer_id']) }} AS customer_key,

    customer_id,
    first_order_date,
    TRIM(city) AS city,
    UPPER(TRIM(country)) AS country,
    LOWER(TRIM(customer_segment)) AS customer_segment,
    LOWER(TRIM(acquisition_channel)) AS acquisition_channel

FROM {{ ref('stg_customers') }}
