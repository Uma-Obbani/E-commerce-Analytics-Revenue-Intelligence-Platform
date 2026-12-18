{{ config(materialized='table') }}

SELECT DISTINCT
    intent,
    INITCAP(REPLACE(intent, '_', ' ')) AS intent_name

FROM (
    SELECT intent
    FROM {{ ref('stg_hf_conversions') }}

    UNION DISTINCT

    SELECT predicted_intent AS intent
    FROM {{ ref('stg_hf_intent_prediction') }}
)

WHERE intent IS NOT NULL