{{ config(materialized='view') }}

SELECT
    c.conversation_id,
    c.customer_id,
    cu.customer_name,
    cu.country,
    cu.language,
    c.conversation_date,
    c.intent AS source_intent,
    c.bot_resolved,
    c.escalated_to_agent,
    c.task_completed,
    c.csat_score,
    m.message_id,
    m.sender,
    m.message_text,
    m.message_timestamp

FROM {{ ref('stg_hf_conversions') }} c

LEFT JOIN {{ ref('stg_hf_customers') }} cu
    ON c.customer_id = cu.customer_id

LEFT JOIN {{ ref('stg_hf_conversion_messages') }} m
    ON c.conversation_id = m.conversation_id