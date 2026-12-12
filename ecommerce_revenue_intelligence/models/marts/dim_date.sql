
{{ config(materialized='table') }}

WITH date_spine AS (

    SELECT
        date_day
    FROM UNNEST(
        GENERATE_DATE_ARRAY(
            DATE '2026-01-01',
            DATE '2027-12-31',
            INTERVAL 1 DAY
        )
    ) AS date_day

)

SELECT
    CAST(FORMAT_DATE('%Y%m%d', date_day) AS INT64) AS date_key,

    date_day,

    EXTRACT(DAY FROM date_day) AS day_of_month,

    EXTRACT(DAYOFWEEK FROM date_day) AS day_of_week,

    FORMAT_DATE('%A', date_day) AS day_name,

    EXTRACT(ISOWEEK FROM date_day) AS week_of_year,

    EXTRACT(MONTH FROM date_day) AS month_number,

    FORMAT_DATE('%B', date_day) AS month_name,

    EXTRACT(QUARTER FROM date_day) AS quarter,

    EXTRACT(YEAR FROM date_day) AS year,

    CASE
        WHEN EXTRACT(DAYOFWEEK FROM date_day) IN (1, 7)
        THEN TRUE
        ELSE FALSE
    END AS is_weekend

FROM date_spine
