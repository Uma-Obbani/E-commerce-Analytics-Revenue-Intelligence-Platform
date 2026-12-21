
SELECT
    campaign_id,
    campaign_name,
    campaign_channel,
    campaign_platform,
    currency,

    COUNT(DISTINCT order_id) AS attributed_orders,
    COUNT(DISTINCT customer_id) AS attributed_customers,
    COUNT(DISTINCT touchpoint_id) AS total_touchpoints,

    SUM(first_touch_attributed_revenue)
        AS first_touch_attributed_revenue,

    SUM(last_touch_attributed_revenue)
        AS last_touch_attributed_revenue,

    SUM(linear_attributed_revenue)
        AS linear_attributed_revenue,

    SUM(position_based_attributed_revenue)
        AS position_based_attributed_revenue,

    SUM(first_touch_weight) AS first_touch_weight,
    SUM(last_touch_weight) AS last_touch_weight,
    SUM(linear_weight) AS linear_weight,
    SUM(position_based_weight) AS position_based_weight

FROM {{ ref('fact_order_attribution') }}

WHERE campaign_id IS NOT NULL

GROUP BY
    campaign_id,
    campaign_name,
    campaign_channel,
    campaign_platform,
    currency
