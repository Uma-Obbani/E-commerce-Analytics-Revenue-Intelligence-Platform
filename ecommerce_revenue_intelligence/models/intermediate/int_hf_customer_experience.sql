{{ config(materialized='view') }}

SELECT
    conversation_id,
    customer_id,
    conversation_date,
    intent,

    bot_resolved,
    escalated_to_agent,
    task_completed,
    csat_score,

    CASE
        WHEN bot_resolved = TRUE
             AND task_completed = TRUE
            THEN 'successful_bot_resolution'

        WHEN escalated_to_agent = TRUE
             AND task_completed = TRUE
            THEN 'successful_agent_resolution'

        WHEN task_completed = FALSE
            THEN 'unresolved'

        ELSE 'other'
    END AS resolution_category

FROM {{ ref('stg_hf_conversions') }}