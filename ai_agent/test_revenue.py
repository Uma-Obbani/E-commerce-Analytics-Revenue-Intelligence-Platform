from bigquery_tools import get_revenue_summary

data = get_revenue_summary()

print("\nREVENUE DATA FROM BIGQUERY")
print("-" * 50)

for row in data:
    print(row)