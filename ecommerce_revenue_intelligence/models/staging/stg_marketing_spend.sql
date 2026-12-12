SELECT
    TRIM(campaign_id) AS campaign_id,
    SAFE_CAST(date AS DATE) AS spend_date,
    spend_eur,
    impressions,
    clicks

FROM {{ source('raw_ecommerce', 'marketing_spend') }}