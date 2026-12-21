
SELECT
    product_id,
    product_name,
    category,
    brand,
    list_price,

    total_orders,
    total_order_items,
    units_sold,

    product_revenue,
    total_product_cost,
    gross_profit,
    gross_margin_pct,

    first_sale_date,
    last_sale_date

FROM {{ ref('int_product_performance') }}
