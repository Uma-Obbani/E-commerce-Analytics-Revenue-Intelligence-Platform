
{{
    config(
        materialized = 'table'
    )
}}

WITH base_dates AS (

    {{
        dbt.date_spine(
            'day',
            "DATE('2000-01-01')",
            "DATE('2030-01-01')"
        )
    }}

),

final AS (

    SELECT
        CAST(date_day AS DATE) AS date_day
    FROM base_dates

)

SELECT *
FROM final
WHERE date_day >= DATE_SUB(CURRENT_DATE(), INTERVAL 5 YEAR)
  AND date_day <= DATE_ADD(CURRENT_DATE(), INTERVAL 30 DAY)
