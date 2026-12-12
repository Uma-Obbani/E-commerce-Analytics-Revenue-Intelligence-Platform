SELECT
    TRIM(event_id) AS event_id,
    TRIM(session_id) AS session_id,
    TRIM(customer_id) AS customer_id,
    SAFE_CAST(event_timestamp AS TIMESTAMP) AS event_timestamp,
    LOWER(TRIM(event_name)) AS event_name,
    TRIM(page_location) AS page_location,
    TRIM(product_id) AS product_id,
    event_value

FROM {{ source('raw_ecommerce', 'ga4_events') }}