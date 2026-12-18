
{{ config(materialized='table') }}

SELECT
    message_id,
    conversation_id,
    customer_id,
    message_timestamp,
    sender,
    message_text,

    -- Message-level attributes
    LENGTH(message_text) AS message_length,

    CASE
        WHEN sender = 'customer' THEN 1
        ELSE 0
    END AS is_customer_message,

    CASE
        WHEN sender = 'bot' THEN 1
        ELSE 0
    END AS is_bot_message

FROM {{ ref('stg_hf_conversion_messages') }}
WHERE message_id IS NOT NULL
