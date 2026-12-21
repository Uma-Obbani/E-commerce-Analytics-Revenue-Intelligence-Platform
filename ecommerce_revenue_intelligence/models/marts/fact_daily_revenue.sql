
WITH daily_metrics AS (

    SELECT
        order_date,
        currency,

        COUNT(DISTINCT order_id) AS total_orders,

        COUNT(DISTINCT CASE
            WHEN order_status = 'completed' THEN order_id
        END) AS completed_orders,

        COUNT(DISTINCT CASE
            WHEN order_status = 'cancelled' THEN order_id
        END) AS cancelled_orders,

        COUNT(DISTINCT customer_id) AS total_customers,

        SUM(CASE
            WHEN order_status = 'completed'
            THEN subtotal
            ELSE 0
        END) AS total_subtotal,

        SUM(CASE
            WHEN order_status = 'completed'
            THEN order_discount
            ELSE 0
        END) AS total_discounts,

        SUM(CASE
            WHEN order_status = 'completed'
            THEN shipping_revenue
            ELSE 0
        END) AS total_shipping_revenue,

        SUM(recognised_revenue) AS recognised_revenue,

        SUM(refund_amount) AS total_refunds,

        SUM(net_revenue) AS net_revenue,

        SUM(refund_count) AS refund_transactions

    FROM {{ ref('int_order_revenue') }}

    GROUP BY
        order_date,
        currency

)

SELECT
    order_date,
    currency,

    total_orders,
    completed_orders,
    cancelled_orders,
    total_customers,

    total_subtotal,
    total_discounts,
    total_shipping_revenue,

    recognised_revenue,
    total_refunds,
    net_revenue,
    refund_transactions,

    SAFE_DIVIDE(
        net_revenue,
        completed_orders
    ) AS average_net_order_value,

    SAFE_DIVIDE(
        total_refunds,
        recognised_revenue
    ) * 100 AS refund_rate_pct,

    SAFE_DIVIDE(
        completed_orders,
        total_orders
    ) * 100 AS order_completion_rate_pct

FROM daily_metrics
