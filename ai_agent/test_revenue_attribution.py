from bigquery_tools import get_revenue_attribution

data = get_revenue_attribution()

print("\nREVENUE ATTRIBUTION")
print("-" * 60)

for row in data:
    print(row)