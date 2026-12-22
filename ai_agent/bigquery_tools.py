
from google.cloud import bigquery

# BigQuery configuration
PROJECT_ID = "analytics-engineering-464208"


# --------------------------------------------------
# 1. Get latest revenue records
# --------------------------------------------------

def get_revenue_summary():

    client = bigquery.Client(project=PROJECT_ID)

    query = """
        SELECT
            order_date,
            currency,
            total_orders,
            recognised_revenue,
            total_refunds,
            net_revenue
        FROM
            `analytics-engineering-464208.analytics_engineering_ecommerce.fact_daily_revenue`
        ORDER BY order_date DESC
        LIMIT 10
    """

    results = client.query(query).result()

    return [
        dict(row.items())
        for row in results
    ]


# --------------------------------------------------
# 2. Get overall revenue metrics
# --------------------------------------------------

def get_revenue_metrics():

    client = bigquery.Client(project=PROJECT_ID)

    query = """
        SELECT
            currency,
            COUNT(*) AS active_days,
            SUM(total_orders) AS total_orders,
            SUM(recognised_revenue) AS total_revenue,
            SUM(total_refunds) AS total_refunds,
            SUM(net_revenue) AS net_revenue,
            SAFE_DIVIDE(
                SUM(recognised_revenue),
                SUM(total_orders)
            ) AS average_order_value

        FROM
            `analytics-engineering-464208.analytics_engineering_ecommerce.fact_daily_revenue`

        GROUP BY currency
    """

    results = client.query(query).result()

    return [
        dict(row.items())
        for row in results
    ]


# --------------------------------------------------
# 3. Get daily revenue trends
# --------------------------------------------------

def get_daily_revenue_trend():

    client = bigquery.Client(project=PROJECT_ID)

    query = """
        SELECT
            order_date,
            currency,
            total_orders,
            recognised_revenue,
            total_refunds,
            net_revenue
        FROM
            `analytics-engineering-464208.analytics_engineering_ecommerce.fact_daily_revenue`
        ORDER BY order_date
    """

    results = client.query(query).result()

    return [
        dict(row.items())
        for row in results
    ]

# --------------------------------------------------
# 4. Get product performance
# --------------------------------------------------

def get_product_performance():

    client = bigquery.Client(project=PROJECT_ID)

    query = """
        SELECT *
        FROM
            `analytics-engineering-464208.analytics_engineering_ecommerce.fact_product_performance`
        ORDER BY product_revenue DESC
        LIMIT 20
    """

    results = client.query(query).result()

    return [
        dict(row.items())
        for row in results
    ]

# --------------------------------------------------
# 5. Get campaign performance
# --------------------------------------------------

def get_campaign_performance():

    client = bigquery.Client(project=PROJECT_ID)

    query = """
        SELECT *
        FROM
            `analytics-engineering-464208.analytics_engineering_ecommerce.fact_campaign_performance`
        ORDER BY total_spend_eur DESC
        LIMIT 20
    """

    results = client.query(query).result()

    return [
        dict(row.items())
        for row in results
    ]

# --------------------------------------------------
# 6. Get revenue attribution
# --------------------------------------------------

def get_revenue_attribution():

    client = bigquery.Client(project=PROJECT_ID)

    query = """
        SELECT
            campaign_id,
            attributed_customers,
            attributed_orders,
            first_touch_attributed_revenue,
            last_touch_attributed_revenue,
            linear_attributed_revenue,
            position_based_attributed_revenue
        FROM
            `analytics-engineering-464208.analytics_engineering_ecommerce.fact_revenue_attribution`
        ORDER BY linear_attributed_revenue DESC
        LIMIT 20
    """

    results = client.query(query).result()

    return [
        dict(row.items())
        for row in results
    ]
