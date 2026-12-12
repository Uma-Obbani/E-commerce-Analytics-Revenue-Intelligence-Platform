WITH sessions AS (

    SELECT
        session_id,
        customer_id,
        session_start,
        DATE(session_start) AS session_date,
        device,
        source,
        medium,
        campaign_id,
        landing_page,
        session_engaged,
        is_converted

    FROM {{ ref('stg_sessions') }}

),

campaigns AS (

    SELECT
        campaign_id,
        campaign_name,
        channel,
        platform,
        objective

    FROM {{ ref('stg_campaigns') }}

)

SELECT

    s.session_id,
    s.customer_id,
    s.session_start,
    s.session_date,

    s.device,
    s.source,
    s.medium,
    s.landing_page,

    s.campaign_id,
    c.campaign_name,
    c.channel AS campaign_channel,
    c.platform AS campaign_platform,
    c.objective AS campaign_objective,

    s.session_engaged,
    s.is_converted

FROM sessions s

LEFT JOIN campaigns c
    ON s.campaign_id = c.campaign_id