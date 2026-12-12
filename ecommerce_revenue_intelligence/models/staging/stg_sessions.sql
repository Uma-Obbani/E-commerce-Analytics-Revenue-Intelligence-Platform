SELECT
    TRIM(session_id) AS session_id,
    TRIM(customer_id) AS customer_id,
    SAFE_CAST(session_start AS TIMESTAMP) AS session_start,
    LOWER(TRIM(device)) AS device,
    LOWER(TRIM(source)) AS source,
    LOWER(TRIM(medium)) AS medium,
    TRIM(campaign_id) AS campaign_id,
    TRIM(landing_page) AS landing_page,
    session_engaged,
    is_converted

FROM {{ source('raw_ecommerce', 'ga4_sessions') }}