{{ config(materialized='view') }}

SELECT
    TRIM(conversation_id) AS conversation_id,
    TRIM(customer_id) AS customer_id,
    CAST(conversation_date AS DATE) AS conversation_date,
    LOWER(TRIM(intent)) AS intent,
    bot_resolved,
    escalated_to_agent,
    task_completed,
    SAFE_CAST(csat_score AS INT64) AS csat_score

FROM {{ source('raw_ecommerce','conversations') }}

WHERE conversation_id IS NOT NULL