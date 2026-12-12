WITH refunds_by_order AS (

    SELECT
        order_id,
        SUM(refund_amount) AS refund_amount,
        COUNT(DISTINCT refund_id) AS refund_count

    FROM {{ ref('stg_refunds') }}

    GROUP BY order_id

),

orders AS (

    SELECT
        order_id,
        customer_id,
        session_id,
        DATE(order_timestamp) AS order_date,
        order_timestamp,
        order_status,
        currency,

        subtotal,
        order_discount,
        shipping_revenue,
        gross_revenue,
        total_revenue

    FROM {{ ref('stg_orders') }}

)

SELECT

    o.order_id,
    o.customer_id,
    o.session_id,
    o.order_date,
    o.order_timestamp,
    o.order_status,
    o.currency,

    o.subtotal,
    o.order_discount,
    o.shipping_revenue,
    o.gross_revenue,
    o.total_revenue,

    CASE
        WHEN o.order_status = 'completed'
        THEN o.total_revenue
        ELSE 0
    END AS recognised_revenue,

    COALESCE(r.refund_amount, 0) AS refund_amount,

    COALESCE(r.refund_count, 0) AS refund_count,

    CASE
        WHEN o.order_status = 'completed'
        THEN o.total_revenue - COALESCE(r.refund_amount, 0)
        ELSE 0
    END AS net_revenue

FROM orders o

LEFT JOIN refunds_by_order r
    ON o.order_id = r.order_id