{{ config(materialized='view') }}

SELECT
    m.message_id,
    m.conversation_id,
    m.customer_id,
    m.message_text,
    p.predicted_intent,
    p.confidence_score,
    p.model_name,
    p.model_version,

    CASE
        WHEN p.confidence_score >= 0.90 THEN 'high'
        WHEN p.confidence_score >= 0.70 THEN 'medium'
        ELSE 'low'
    END AS confidence_category

FROM {{ ref('stg_hf_conversion_messages') }} m

LEFT JOIN {{ ref('stg_hf_intent_prediction') }} p
    ON m.message_id = p.message_id

WHERE m.sender = 'customer'