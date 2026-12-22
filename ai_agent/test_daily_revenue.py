from bigquery_tools import get_daily_revenue_trend

data = get_daily_revenue_trend()

print("\nDAILY REVENUE ANALYSIS")
print("-" * 60)

for row in data:
    print(row)