
from google.cloud import bigquery

PROJECT_ID = "analytics-engineering-464208"

def get_bigquery_client():
    return bigquery.Client(project=PROJECT_ID)


def get_revenue_attribution():
    client = get_bigquery_client()

    query = """
        SELECT *
        FROM `analytics-engineering-464208.analytics_engineering_ecommerce.fact_revenue_attribution`
        LIMIT 1000
    """

    return client.query(query).to_dataframe()
