{{ config(materialized='table') }}

SELECT
    ms.campaign_id,
    d.date_key,
    ms.spend_date,
    ms.spend_eur,
    ms.impressions,
    ms.cpm

FROM {{ ref('int_marketing_spend') }} AS ms

LEFT JOIN {{ ref('dim_date') }} AS d
    ON ms.spend_date = d.date_day