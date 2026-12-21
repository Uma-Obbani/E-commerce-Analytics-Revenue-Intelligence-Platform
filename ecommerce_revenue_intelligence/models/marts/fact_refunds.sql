
SELECT
    order_id,
    customer_id,
    session_id,
    order_date,
    order_timestamp,
    order_status,
    currency,

    refund_amount,
    refund_count,

    recognised_revenue,
    net_revenue,

    SAFE_DIVIDE(
        refund_amount,
        recognised_revenue
    ) * 100 AS refund_rate_pct

FROM {{ ref('int_order_revenue') }}

WHERE refund_count > 0
