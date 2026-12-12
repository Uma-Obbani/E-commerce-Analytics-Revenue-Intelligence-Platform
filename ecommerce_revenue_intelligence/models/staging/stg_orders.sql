SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    TRIM(session_id) AS session_id,
    order_timestamp,
    LOWER(TRIM(order_status)) AS order_status,
    UPPER(TRIM(currency)) AS currency,
    subtotal,
    order_discount,
    shipping_revenue,
    gross_revenue,
    total_revenue

FROM {{ source('raw_ecommerce', 'orders') }}