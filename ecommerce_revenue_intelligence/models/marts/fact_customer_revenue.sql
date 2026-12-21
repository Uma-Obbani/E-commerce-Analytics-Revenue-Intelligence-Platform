
SELECT
    customer_id,

    first_order_date,
    first_completed_order_date,
    last_completed_order_date,

    city,
    country,
    customer_segment,
    acquisition_channel,

    total_orders,
    completed_orders,
    cancelled_orders,

    lifetime_recognised_revenue,
    lifetime_refunds,
    lifetime_net_revenue,

    average_net_order_value,

    customer_purchase_type,

    SAFE_DIVIDE(
        lifetime_refunds,
        lifetime_recognised_revenue
    ) * 100 AS lifetime_refund_rate_pct,

    SAFE_DIVIDE(
        lifetime_net_revenue,
        lifetime_recognised_revenue
    ) * 100 AS lifetime_revenue_retention_pct

FROM {{ ref('int_customer_order_summary') }}
