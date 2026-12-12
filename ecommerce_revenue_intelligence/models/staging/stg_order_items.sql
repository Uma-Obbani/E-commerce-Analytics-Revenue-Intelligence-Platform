SELECT
    TRIM(order_item_id) AS order_item_id,
    TRIM(order_id) AS order_id,
    TRIM(product_id) AS product_id,
    quantity,
    unit_price,
    discount_amount,
    line_revenue,
    unit_cost,

    line_revenue - (unit_cost * quantity) AS item_gross_profit

FROM {{ source('raw_ecommerce', 'order_items') }}