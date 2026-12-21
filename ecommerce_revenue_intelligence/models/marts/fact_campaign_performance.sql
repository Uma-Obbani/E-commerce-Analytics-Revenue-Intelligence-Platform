
SELECT
    campaign_id,
    campaign_name,
    channel,
    platform,
    objective,
    start_date,
    end_date,

    spend_date,
    total_spend_eur,
    total_impressions,
    total_clicks,

    cost_per_click_eur,
    click_through_rate_pct,
    cost_per_thousand_impressions_eur

FROM {{ ref('int_campaign_performance') }}
