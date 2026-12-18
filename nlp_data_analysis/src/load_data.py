
from google.cloud import bigquery
import pandas as pd
from pathlib import Path

# 1. BigQuery configuration
PROJECT_ID = "analytics-engineering-464208"
DATASET_ID = "analytics_engineering_ecommerce"
TABLE_NAME = "fact_hf_messages"

# 2. Connect to BigQuery
client = bigquery.Client(project=PROJECT_ID)

# 3. Retrieve customer messages
query = f"""
SELECT
    message_id,
    conversation_id,
    customer_id,
    message_timestamp,
    sender,
    message_text
FROM `{PROJECT_ID}.{DATASET_ID}.{TABLE_NAME}`
WHERE LOWER(sender) = 'customer'
  AND message_text IS NOT NULL
"""

# 4. Execute query
df = client.query(query).to_dataframe()

# 5. Display results
print("Total customer messages:", len(df))
print(df.head())

# 6. Save locally
output_path = Path(__file__).resolve().parents[1] / "data" / "customer_messages.csv"
df.to_csv(output_path, index=False)

print(f"Data saved to: {output_path}")
