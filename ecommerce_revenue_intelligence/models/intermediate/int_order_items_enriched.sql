SELECT 

 -- Order item identifiers
    oi.order_item_id,
    oi.order_id,
    oi.product_id,

    -- Customer and order information
    o.customer_id,
    o.session_id,
    DATE(o.order_timestamp) AS order_date,
    o.order_timestamp,
    o.order_status,
    o.currency,

    -- Product information
    p.product_name,
    p.category AS product_category,
    p.brand,
    p.list_price,

    -- Item-level financial metrics
    oi.quantity,
    oi.unit_price,
    oi.discount_amount,
    oi.line_revenue,
    oi.unit_cost,
    oi.item_gross_profit,

    SAFE_DIVIDE(
        oi.item_gross_profit,
        oi.line_revenue
    ) * 100 AS item_gross_margin_pct

 FROM {{ ref('stg_order_items') }} oi
    LEFT JOIN {{ ref('stg_orders') }} o
    ON oi.order_id = o.order_id
    LEFT JOIN {{ ref('stg_products') }} p
    ON oi.product_id = p.product_id
    
