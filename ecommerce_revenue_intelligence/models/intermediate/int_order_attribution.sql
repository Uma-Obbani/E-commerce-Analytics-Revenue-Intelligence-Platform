WITH touchpoints AS (

    SELECT *
    FROM {{ ref('int_order_touchpoints_30d') }}

    WHERE touchpoint_id IS NOT NULL

),

ranked_touchpoints AS (

    SELECT

        *,

        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY
                CASE WHEN is_order_session THEN 0 ELSE 1 END,
                touchpoint_timestamp DESC,
                touchpoint_id DESC
        ) AS last_touch_attribution_rank

    FROM touchpoints

),

attribution_weights AS (

    SELECT

        *,

        -- First-touch attribution
        CASE
            WHEN first_touch_rank = 1 THEN 1.0
            ELSE 0.0
        END AS first_touch_weight,

        -- Last-touch attribution
        -- Prefer the touchpoint from the purchase session.
        CASE
            WHEN last_touch_attribution_rank = 1 THEN 1.0
            ELSE 0.0
        END AS last_touch_weight,

        -- Linear attribution
        SAFE_DIVIDE(
            1.0,
            eligible_touchpoint_count
        ) AS linear_weight,

        -- Position-based attribution
        CASE
            WHEN eligible_touchpoint_count = 1
                THEN 1.0

            WHEN eligible_touchpoint_count = 2
                THEN 0.5

            WHEN eligible_touchpoint_count >= 3
                 AND first_touch_rank = 1
                THEN 0.4

            WHEN eligible_touchpoint_count >= 3
                 AND last_touch_rank = 1
                THEN 0.4

            WHEN eligible_touchpoint_count >= 3
                THEN SAFE_DIVIDE(
                    0.2,
                    eligible_touchpoint_count - 2
                )

            ELSE 0.0
        END AS position_based_weight

    FROM ranked_touchpoints

)

SELECT

    order_id,
    customer_id,
    order_timestamp,
    currency,

    touchpoint_id,
    touchpoint_timestamp,
    days_before_order,

    touchpoint_channel,
    touchpoint_type,

    campaign_id,
    campaign_name,
    campaign_channel,
    campaign_platform,

    device,
    source,
    medium,

    eligible_touchpoint_count,

    first_touch_rank,
    last_touch_rank,
    is_order_session,

    order_net_revenue,

    first_touch_weight,
    last_touch_weight,
    linear_weight,
    position_based_weight,

    -- Allocated revenue under each model

    order_net_revenue * first_touch_weight
        AS first_touch_attributed_revenue,

    order_net_revenue * last_touch_weight
        AS last_touch_attributed_revenue,

    order_net_revenue * linear_weight
        AS linear_attributed_revenue,

    order_net_revenue * position_based_weight
        AS position_based_attributed_revenue

FROM attribution_weights