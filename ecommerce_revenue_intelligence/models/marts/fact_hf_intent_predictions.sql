
{{ config(materialized='table') }}

SELECT
    prediction_id,
    message_id,
    conversation_id,
    predicted_intent,
    confidence_score,
    model_name,
    model_version,

    -- Confidence classification
    CASE
        WHEN confidence_score >= 0.90 THEN 'high'
        WHEN confidence_score >= 0.70 THEN 'medium'
        ELSE 'low'
    END AS confidence_category,

    -- Low-confidence flag
    CASE
        WHEN confidence_score < 0.70 THEN 1
        ELSE 0
    END AS low_confidence_flag

FROM {{ ref('stg_hf_intent_prediction') }}
WHERE prediction_id IS NOT NULL
