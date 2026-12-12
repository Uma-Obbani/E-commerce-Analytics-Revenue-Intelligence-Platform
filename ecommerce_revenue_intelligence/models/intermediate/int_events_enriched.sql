SELECT

    -- Event identifiers
    e.event_id,
    e.session_id,
    e.customer_id,

    -- Event information
    e.event_timestamp,
    DATE(e.event_timestamp) AS event_date,
    e.event_name,
    e.page_location,

    -- Product information
    e.product_id,
    p.product_name,
    p.category AS product_category,
    p.brand,

    -- Session information
    s.device,
    s.source,
    s.medium,
    s.campaign_id,
    s.campaign_name,
    s.campaign_channel,
    s.landing_page,
    s.session_engaged,
    s.is_converted,

    -- Event indicators
    CASE WHEN e.event_name = 'page_view'
         THEN 1 ELSE 0 END AS is_page_view,

    CASE WHEN e.event_name = 'view_item'
         THEN 1 ELSE 0 END AS is_product_view,

    CASE WHEN e.event_name = 'add_to_cart'
         THEN 1 ELSE 0 END AS is_add_to_cart,

    CASE WHEN e.event_name = 'begin_checkout'
         THEN 1 ELSE 0 END AS is_begin_checkout,

    CASE WHEN e.event_name = 'purchase'
         THEN 1 ELSE 0 END AS is_purchase

FROM {{ ref('stg_events') }} e

LEFT JOIN {{ ref('int_session_attribution') }} s
    ON e.session_id = s.session_id

LEFT JOIN {{ ref('stg_products') }} p
    ON e.product_id = p.product_id