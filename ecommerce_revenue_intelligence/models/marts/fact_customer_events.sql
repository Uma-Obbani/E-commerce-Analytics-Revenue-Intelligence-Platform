
SELECT

    -- Event identifiers
    event_id,
    session_id,
    customer_id,

    -- Event information
    event_timestamp,
    event_date,
    event_name,
    page_location,

    -- Product information
    product_id,
    product_name,
    product_category,
    brand,

    -- Session and attribution information
    device,
    source,
    medium,
    campaign_id,
    campaign_name,
    campaign_channel,
    landing_page,
    session_engaged,
    is_converted,

    -- Event indicators
    is_page_view,
    is_product_view,
    is_add_to_cart,
    is_begin_checkout,
    is_purchase,

    -- Fact measures
    1 AS event_count

FROM {{ ref('int_events_enriched') }}
