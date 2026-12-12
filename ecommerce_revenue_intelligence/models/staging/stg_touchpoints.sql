SELECT
    TRIM(touchpoint_id) AS touchpoint_id,
    TRIM(customer_id) AS customer_id,
    TRIM(session_id) AS session_id,
    SAFE_CAST(touchpoint_timestamp AS TIMESTAMP) AS touchpoint_timestamp,
    LOWER(TRIM(channel)) AS channel,
    TRIM(campaign_id) AS campaign_id,
    LOWER(TRIM(touchpoint_type)) AS touchpoint_type

FROM {{ source('raw_ecommerce', 'marketing_touchpoints') }}