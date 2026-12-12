WITH touchpoints AS (

    SELECT
        touchpoint_id,
        customer_id,
        session_id,
        touchpoint_timestamp,
        channel,
        campaign_id,
        touchpoint_type

    FROM {{ ref('stg_touchpoints') }}

)

SELECT

    -- Touchpoint information
    t.touchpoint_id,
    t.customer_id,
    t.session_id,
    t.touchpoint_timestamp,
    t.channel AS touchpoint_channel,
    t.touchpoint_type,

    -- Campaign information
    t.campaign_id,
    c.campaign_name,
    c.channel AS campaign_channel,
    c.platform AS campaign_platform,
    c.objective AS campaign_objective,

    -- Session information
    s.session_date,
    s.device,
    s.source,
    s.medium,
    s.landing_page,
    s.session_engaged,
    s.is_converted

FROM touchpoints t

LEFT JOIN {{ ref('stg_campaigns') }} c
    ON t.campaign_id = c.campaign_id

LEFT JOIN {{ ref('int_session_attribution') }} s
    ON t.session_id = s.session_id