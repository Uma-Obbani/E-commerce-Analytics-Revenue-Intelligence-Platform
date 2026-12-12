WITH campaign_spend AS (

    SELECT
        campaign_id,
        spend_date,

        SUM(spend_eur) AS total_spend_eur,
        SUM(impressions) AS total_impressions,
        SUM(clicks) AS total_clicks

    FROM {{ ref('stg_marketing_spend') }}

    GROUP BY
        campaign_id,
        spend_date

)

SELECT

    -- Campaign information
    c.campaign_id,
    c.campaign_name,
    c.channel,
    c.platform,
    c.objective,
    c.start_date,
    c.end_date,

    -- Spend information
    s.spend_date,
    s.total_spend_eur,
    s.total_impressions,
    s.total_clicks,

    -- Marketing KPIs
    SAFE_DIVIDE(
        s.total_spend_eur,
        s.total_clicks
    ) AS cost_per_click_eur,

    SAFE_DIVIDE(
        s.total_clicks,
        s.total_impressions
    ) * 100 AS click_through_rate_pct,

    SAFE_DIVIDE(
        s.total_spend_eur * 1000,
        s.total_impressions
    ) AS cost_per_thousand_impressions_eur

FROM campaign_spend s

LEFT JOIN {{ ref('stg_campaigns') }} c
    ON s.campaign_id = c.campaign_id