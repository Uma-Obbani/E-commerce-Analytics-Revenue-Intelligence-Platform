WITH event_metrics AS (

    SELECT
        session_id,

        COUNT(*) AS total_events,

        COUNTIF(event_name = 'page_view')
            AS page_view_events,

        COUNTIF(event_name = 'view_item')
            AS view_item_events,

        COUNTIF(event_name = 'add_to_cart')
            AS add_to_cart_events,

        COUNTIF(event_name = 'begin_checkout')
            AS checkout_events,

        COUNTIF(event_name = 'purchase')
            AS purchase_events,

        MIN(IF(
            event_name = 'view_item',
            event_timestamp,
            NULL
        )) AS first_view_item_at,

        MIN(IF(
            event_name = 'add_to_cart',
            event_timestamp,
            NULL
        )) AS first_add_to_cart_at,

        MIN(IF(
            event_name = 'begin_checkout',
            event_timestamp,
            NULL
        )) AS first_checkout_at,

        MIN(IF(
            event_name = 'purchase',
            event_timestamp,
            NULL
        )) AS first_purchase_at

    FROM {{ ref('int_events_enriched') }}

    GROUP BY session_id

)

SELECT

    s.session_id,
    s.customer_id,
    s.session_date,
    s.device,
    s.source,
    s.medium,
    s.campaign_id,
    s.campaign_name,
    s.landing_page,

    s.session_engaged,
    s.is_converted,

    COALESCE(e.total_events, 0) AS total_events,

    COALESCE(e.page_view_events, 0) AS page_view_events,
    COALESCE(e.view_item_events, 0) AS view_item_events,
    COALESCE(e.add_to_cart_events, 0) AS add_to_cart_events,
    COALESCE(e.checkout_events, 0) AS checkout_events,
    COALESCE(e.purchase_events, 0) AS purchase_events,

    e.first_view_item_at,
    e.first_add_to_cart_at,
    e.first_checkout_at,
    e.first_purchase_at,

    CASE WHEN e.view_item_events > 0
         THEN TRUE ELSE FALSE
    END AS has_view_item,

    CASE WHEN e.add_to_cart_events > 0
         THEN TRUE ELSE FALSE
    END AS has_add_to_cart,

    CASE WHEN e.checkout_events > 0
         THEN TRUE ELSE FALSE
    END AS has_checkout,

    CASE WHEN e.purchase_events > 0
         THEN TRUE ELSE FALSE
    END AS has_purchase

FROM {{ ref('int_session_attribution') }} s

LEFT JOIN event_metrics e
    ON s.session_id = e.session_id