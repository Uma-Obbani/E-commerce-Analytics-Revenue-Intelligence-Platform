WITH completed_order_items AS (

    SELECT
        oi.order_item_id,
        oi.order_id,
        oi.product_id,
        oi.quantity,
        oi.unit_price,
        oi.discount_amount,
        oi.line_revenue,
        oi.unit_cost,

        DATE(o.order_timestamp) AS order_date

    FROM {{ ref('stg_order_items') }} oi

    INNER JOIN {{ ref('stg_orders') }} o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'completed'

),

product_metrics AS (

    SELECT
        product_id,

        COUNT(DISTINCT order_id) AS total_orders,

        COUNT(DISTINCT order_item_id) AS total_order_items,

        SUM(quantity) AS units_sold,

        SUM(line_revenue) AS product_revenue,

        SUM(unit_cost * quantity) AS total_product_cost,

        SUM(
            line_revenue - (unit_cost * quantity)
        ) AS gross_profit,

        SAFE_DIVIDE(
            SUM(line_revenue - (unit_cost * quantity)),
            SUM(line_revenue)
        ) * 100 AS gross_margin_pct,

        MIN(order_date) AS first_sale_date,

        MAX(order_date) AS last_sale_date

    FROM completed_order_items

    GROUP BY product_id

)

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.brand,
    p.list_price,

    COALESCE(m.total_orders, 0) AS total_orders,
    COALESCE(m.total_order_items, 0) AS total_order_items,
    COALESCE(m.units_sold, 0) AS units_sold,

    COALESCE(m.product_revenue, 0) AS product_revenue,
    COALESCE(m.total_product_cost, 0) AS total_product_cost,
    COALESCE(m.gross_profit, 0) AS gross_profit,

    COALESCE(m.gross_margin_pct, 0) AS gross_margin_pct,

    m.first_sale_date,
    m.last_sale_date

FROM {{ ref('stg_products') }} p

LEFT JOIN product_metrics m
    ON p.product_id = m.product_id