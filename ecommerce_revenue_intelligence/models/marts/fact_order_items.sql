
{{ config(materialized='table') }}

SELECT
    oi.order_item_id,
    oi.order_id,
    p.product_key,

    oi.product_id,
    oi.quantity,
    oi.unit_price,
    oi.discount_amount,
    oi.line_revenue,
    oi.unit_cost,
    oi.item_gross_profit

FROM {{ ref('stg_order_items') }} AS oi

LEFT JOIN {{ ref('dim_products') }} AS p
    ON oi.product_id = p.product_id
