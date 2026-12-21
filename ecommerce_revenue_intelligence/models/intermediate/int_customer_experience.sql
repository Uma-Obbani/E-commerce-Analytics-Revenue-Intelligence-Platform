
WITH customer_events AS (

    SELECT
        customer_id,
        COUNT(*) AS total_events,
        COUNTIF(is_page_view = 1) AS total_page_views,
        COUNTIF(is_product_view = 1) AS total_product_views,
        COUNTIF(is_add_to_cart = 1) AS total_add_to_cart,
        COUNTIF(is_begin_checkout = 1) AS total_checkouts,
        COUNTIF(is_purchase = 1) AS total_purchase_events,
        COUNT(DISTINCT session_id) AS total_sessions,
        MAX(event_timestamp) AS last_activity_timestamp

    FROM {{ ref('int_events_enriched') }}

    WHERE customer_id IS NOT NULL

    GROUP BY customer_id

),

customer_orders AS (

    SELECT
        customer_id,
        total_orders,
        completed_orders,
        cancelled_orders,
        lifetime_recognised_revenue,
        lifetime_refunds,
        lifetime_net_revenue,
        first_completed_order_date,
        last_completed_order_date,
        average_net_order_value,
        customer_purchase_type

    FROM {{ ref('int_customer_order_summary') }}

)

SELECT
    c.customer_id,
    c.customer_segment,
    c.acquisition_channel,

    COALESCE(e.total_events, 0) AS total_events,
    COALESCE(e.total_page_views, 0) AS total_page_views,
    COALESCE(e.total_product_views, 0) AS total_product_views,
    COALESCE(e.total_add_to_cart, 0) AS total_add_to_cart,
    COALESCE(e.total_checkouts, 0) AS total_checkouts,
    COALESCE(e.total_purchase_events, 0) AS total_purchase_events,
    COALESCE(e.total_sessions, 0) AS total_sessions,

    e.last_activity_timestamp,

    COALESCE(o.total_orders, 0) AS total_orders,
    COALESCE(o.completed_orders, 0) AS completed_orders,
    COALESCE(o.cancelled_orders, 0) AS cancelled_orders,

    COALESCE(o.lifetime_recognised_revenue, 0)
        AS lifetime_recognised_revenue,

    COALESCE(o.lifetime_refunds, 0) AS lifetime_refunds,

    COALESCE(o.lifetime_net_revenue, 0) AS lifetime_net_revenue,

    o.first_completed_order_date,
    o.last_completed_order_date,
    o.average_net_order_value,
    COALESCE(o.customer_purchase_type, 'no_completed_orders')
        AS customer_purchase_type,

    SAFE_DIVIDE(
        COALESCE(e.total_add_to_cart, 0),
        COALESCE(e.total_product_views, 0)
    ) * 100 AS add_to_cart_rate_pct,

    SAFE_DIVIDE(
        COALESCE(e.total_purchase_events, 0),
        COALESCE(e.total_sessions, 0)
    ) * 100 AS session_purchase_rate_pct

FROM {{ ref('stg_customers') }} c

LEFT JOIN customer_events e
    ON c.customer_id = e.customer_id

LEFT JOIN customer_orders o
    ON c.customer_id = o.customer_id
