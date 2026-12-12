WITH completed_orders AS (

    SELECT
        order_id,
        customer_id,
        session_id AS order_session_id,
        order_timestamp,
        currency,
        recognised_revenue,
        refund_amount,
        net_revenue

    FROM {{ ref('int_order_revenue') }}

    WHERE order_status = 'completed'

),

eligible_touchpoints AS (

    SELECT

        -- Order information
        o.order_id,
        o.customer_id,
        o.order_session_id,
        o.order_timestamp,
        o.currency,
        o.recognised_revenue AS order_recognised_revenue,
        o.refund_amount AS order_refund_amount,
        o.net_revenue AS order_net_revenue,

        -- Touchpoint information
        t.touchpoint_id,
        t.session_id AS touchpoint_session_id,
        t.touchpoint_timestamp,
        t.touchpoint_channel,
        t.touchpoint_type,
        t.campaign_id,
        t.campaign_name,
        t.campaign_channel,
        t.campaign_platform,

        -- Session information
        t.device,
        t.source,
        t.medium,
        t.landing_page,

        -- Time between touchpoint and order
        TIMESTAMP_DIFF(
            o.order_timestamp,
            t.touchpoint_timestamp,
            DAY
        ) AS days_before_order,

        -- Identify the session in which the order was placed
        CASE
            WHEN t.touchpoint_id IS NOT NULL
             AND o.order_session_id = t.session_id
            THEN TRUE
            ELSE FALSE
        END AS is_order_session

    FROM completed_orders o

    LEFT JOIN {{ ref('int_touchpoints_enriched') }} t

        ON o.customer_id = t.customer_id

        AND t.touchpoint_timestamp
            <= o.order_timestamp

        AND t.touchpoint_timestamp
            >= TIMESTAMP_SUB(
                o.order_timestamp,
                INTERVAL 30 DAY
            )

),

ranked_touchpoints AS (

    SELECT

        *,

        COUNTIF(touchpoint_id IS NOT NULL)
            OVER (
                PARTITION BY order_id
            ) AS eligible_touchpoint_count,

        CASE
            WHEN touchpoint_id IS NOT NULL
            THEN ROW_NUMBER() OVER (
                PARTITION BY order_id
                ORDER BY touchpoint_timestamp ASC, touchpoint_id ASC
            )
        END AS first_touch_rank,

        CASE
            WHEN touchpoint_id IS NOT NULL
            THEN ROW_NUMBER() OVER (
                PARTITION BY order_id
                ORDER BY touchpoint_timestamp DESC, touchpoint_id DESC
            )
        END AS last_touch_rank

    FROM eligible_touchpoints

)

SELECT *
FROM ranked_touchpoints