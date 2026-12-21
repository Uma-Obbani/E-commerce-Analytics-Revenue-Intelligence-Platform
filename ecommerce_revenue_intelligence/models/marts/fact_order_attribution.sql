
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

    first_touch_attributed_revenue,
    last_touch_attributed_revenue,
    linear_attributed_revenue,
    position_based_attributed_revenue

FROM {{ ref('int_order_attribution') }}
