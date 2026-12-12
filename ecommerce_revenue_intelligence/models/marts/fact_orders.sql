
{{ config(materialized='table') }}

SELECT
    o.order_id,

    c.customer_key,
    d.date_key,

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
    o.recognised_revenue,
    o.refund_amount,
    o.refund_count,
    o.net_revenue,

    1 AS order_count

FROM {{ ref('int_order_revenue') }} AS o

LEFT JOIN {{ ref('dim_customers') }} AS c
    ON o.customer_id = c.customer_id

LEFT JOIN {{ ref('dim_date') }} AS d
    ON o.order_date = d.date_day
