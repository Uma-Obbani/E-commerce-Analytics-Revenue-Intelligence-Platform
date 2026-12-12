{{ config(materialized='table') }}

SELECT
    campaign_id,
    spend_date,
    spend_eur,
    impressions,

    SAFE_DIVIDE(
        spend_eur * 1000,
        impressions
    ) AS cpm

FROM {{ ref('stg_marketing_spend') }}