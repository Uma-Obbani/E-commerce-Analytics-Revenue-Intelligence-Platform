
WITH campaign_spend AS (

    SELECT
        campaign_id,
        SUM(spend_eur) AS total_spend_eur,
        SUM(impressions) AS total_impressions,
        SUM(clicks) AS total_clicks

    FROM {{ ref('stg_marketing_spend') }}

    GROUP BY campaign_id

),

campaign_revenue AS (

    SELECT
        campaign_id,
        currency,

        SUM(attributed_orders) AS attributed_orders,
        SUM(attributed_customers) AS attributed_customers,

        SUM(first_touch_attributed_revenue)
            AS first_touch_revenue,

        SUM(last_touch_attributed_revenue)
            AS last_touch_revenue,

        SUM(linear_attributed_revenue)
            AS linear_revenue,

        SUM(position_based_attributed_revenue)
            AS position_based_revenue

    FROM {{ ref('fact_revenue_attribution') }}

    GROUP BY campaign_id, currency

)

SELECT
    r.campaign_id,
    c.campaign_name,
    c.channel,
    c.platform,
    r.currency,

    COALESCE(s.total_spend_eur, 0) AS total_spend_eur,
    COALESCE(s.total_impressions, 0) AS total_impressions,
    COALESCE(s.total_clicks, 0) AS total_clicks,

    r.attributed_orders,
    r.attributed_customers,

    r.first_touch_revenue,
    r.last_touch_revenue,
    r.linear_revenue,
    r.position_based_revenue,

    SAFE_DIVIDE(
        r.first_touch_revenue,
        s.total_spend_eur
    ) AS first_touch_roas,

    SAFE_DIVIDE(
        r.last_touch_revenue,
        s.total_spend_eur
    ) AS last_touch_roas,

    SAFE_DIVIDE(
        r.linear_revenue,
        s.total_spend_eur
    ) AS linear_roas,

    SAFE_DIVIDE(
        r.position_based_revenue,
        s.total_spend_eur
    ) AS position_based_roas,

    SAFE_DIVIDE(
        s.total_spend_eur,
        s.total_clicks
    ) AS cost_per_click_eur

FROM campaign_revenue r

LEFT JOIN campaign_spend s
    ON r.campaign_id = s.campaign_id

LEFT JOIN {{ ref('stg_campaigns') }} c
    ON r.campaign_id = c.campaign_id
