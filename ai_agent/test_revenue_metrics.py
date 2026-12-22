from bigquery_tools import get_revenue_metrics

metrics = get_revenue_metrics()

print("\nREVENUE METRICS FROM BIGQUERY")
print("-" * 50)

for row in metrics:
    print(row)