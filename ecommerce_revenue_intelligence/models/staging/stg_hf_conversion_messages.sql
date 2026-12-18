{{ config(materialized='view') }}

SELECT
    TRIM(message_id) AS message_id,
    TRIM(conversation_id) AS conversation_id,
    TRIM(customer_id) AS customer_id,
    SAFE_CAST(message_timestamp AS TIMESTAMP) AS message_timestamp,
    LOWER(TRIM(sender)) AS sender,
    TRIM(message_text) AS message_text

FROM {{ source('raw_ecommerce', 'hf_convesrion_messages') }}

WHERE message_id IS NOT NULL