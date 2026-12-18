{{ config(materialized='view') }}

SELECT
    TRIM(prediction_id) AS prediction_id,
    TRIM(message_id) AS message_id,
    TRIM(conversation_id) AS conversation_id,
    LOWER(TRIM(predicted_intent)) AS predicted_intent,
    SAFE_CAST(confidence_score AS FLOAT64) AS confidence_score,
    TRIM(model_name) AS model_name,
    TRIM(model_version) AS model_version

FROM {{ source('raw_ecommerce', 'hf_intent_prediction') }}

WHERE prediction_id IS NOT NULL