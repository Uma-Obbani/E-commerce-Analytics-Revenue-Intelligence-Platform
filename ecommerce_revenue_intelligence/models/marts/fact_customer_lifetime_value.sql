
SELECT
    customer_id,
    first_order_date,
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

    first_completed_order_date,
    last_completed_order_date,

    average_net_order_value,
    customer_purchase_type

FROM {{ ref('int_customer_order_summary') }}
