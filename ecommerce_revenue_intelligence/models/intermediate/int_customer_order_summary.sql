WITH customer_order_metrics AS (

    SELECT
        customer_id,

        COUNT(DISTINCT order_id) AS total_orders,

        COUNT(DISTINCT CASE
            WHEN order_status = 'completed'
            THEN order_id
        END) AS completed_orders,

        COUNT(DISTINCT CASE
            WHEN order_status = 'cancelled'
            THEN order_id
        END) AS cancelled_orders,

        SUM(recognised_revenue) AS lifetime_recognised_revenue,

        SUM(refund_amount) AS lifetime_refunds,

        SUM(net_revenue) AS lifetime_net_revenue,

        MIN(
            CASE
                WHEN order_status = 'completed'
                THEN order_date
            END
        ) AS first_completed_order_date,

        MAX(
            CASE
                WHEN order_status = 'completed'
                THEN order_date
            END
        ) AS last_completed_order_date

    FROM {{ ref('int_order_revenue') }}

    GROUP BY customer_id

)

SELECT

    c.customer_id,
    c.first_order_date,
    c.city,
    c.country,
    c.customer_segment,
    c.acquisition_channel,

    COALESCE(m.total_orders, 0) AS total_orders,
    COALESCE(m.completed_orders, 0) AS completed_orders,
    COALESCE(m.cancelled_orders, 0) AS cancelled_orders,

    COALESCE(m.lifetime_recognised_revenue, 0)
        AS lifetime_recognised_revenue,

    COALESCE(m.lifetime_refunds, 0)
        AS lifetime_refunds,

    COALESCE(m.lifetime_net_revenue, 0)
        AS lifetime_net_revenue,

    m.first_completed_order_date,
    m.last_completed_order_date,

    SAFE_DIVIDE(
        COALESCE(m.lifetime_net_revenue, 0),
        m.completed_orders
    ) AS average_net_order_value,

    CASE
        WHEN COALESCE(m.completed_orders, 0) >= 2
        THEN 'repeat_customer'
        WHEN COALESCE(m.completed_orders, 0) = 1
        THEN 'one_time_customer'
        ELSE 'no_completed_orders'
    END AS customer_purchase_type

FROM {{ ref('stg_customers') }} c

LEFT JOIN customer_order_metrics m
    ON c.customer_id = m.customer_id