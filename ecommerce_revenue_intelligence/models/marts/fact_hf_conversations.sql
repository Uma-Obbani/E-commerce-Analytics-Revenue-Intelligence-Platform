
{{ config(materialized='table') }}

SELECT
    conversation_id,
    customer_id,
    conversation_date,
    intent,
    bot_resolved,
    escalated_to_agent,
    task_completed,
    csat_score,
    resolution_category,

    -- Business KPI flags
    CASE
        WHEN bot_resolved = TRUE
             AND task_completed = TRUE
        THEN 1 ELSE 0
    END AS successful_bot_resolution,

    CASE
        WHEN escalated_to_agent = TRUE
             AND task_completed = TRUE
        THEN 1 ELSE 0
    END AS successful_agent_resolution,

    CASE
        WHEN task_completed = FALSE
        THEN 1 ELSE 0
    END AS unresolved_conversation

FROM {{ ref('int_hf_customer_experience') }}
