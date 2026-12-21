
SELECT
    customer_id,
    customer_segment,
    acquisition_channel,

    total_events,
    total_page_views,
    total_product_views,
    total_add_to_cart,
    total_checkouts,
    total_purchase_events,
    total_sessions,

    last_activity_timestamp,

    total_orders,
    completed_orders,
    cancelled_orders,

    lifetime_recognised_revenue,
    lifetime_refunds,
    lifetime_net_revenue,

    first_completed_order_date,
    last_completed_order_date,
    average_net_order_value,
    customer_purchase_type,

    add_to_cart_rate_pct,
    session_purchase_rate_pct

FROM {{ ref('int_customer_experience') }}
