
{{ config(materialized='table') }}

SELECT
    {{ dbt_utils.generate_surrogate_key(['product_id']) }} AS product_key,

    product_id,
    TRIM(product_name) AS product_name,
    LOWER(TRIM(category)) AS category,
    TRIM(brand) AS brand,
    list_price

FROM {{ ref('stg_products') }}
