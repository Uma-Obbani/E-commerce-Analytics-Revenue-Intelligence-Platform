SELECT
    TRIM(product_id) AS product_id,
    TRIM(product_name) AS product_name,
    TRIM(category) AS category,
    TRIM(brand) AS brand,
    list_price,
    unit_cost

FROM {{ source('raw_ecommerce', 'products') }}