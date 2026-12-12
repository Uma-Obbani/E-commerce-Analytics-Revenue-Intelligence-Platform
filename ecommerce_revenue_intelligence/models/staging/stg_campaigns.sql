SELECT
    TRIM(campaign_id) AS campaign_id,
    TRIM(campaign_name) AS campaign_name,
    LOWER(TRIM(channel)) AS channel,
    LOWER(TRIM(platform)) AS platform,
    LOWER(TRIM(objective)) AS objective,
    SAFE_CAST(start_date AS DATE) AS start_date,
    SAFE_CAST(end_date AS DATE) AS end_date

FROM {{ source('raw_ecommerce', 'marketing_campaigns') }}