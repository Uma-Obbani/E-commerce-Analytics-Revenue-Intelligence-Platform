from bigquery_tools import get_product_performance

data = get_product_performance()

print("\nPRODUCT PERFORMANCE")
print("-" * 60)

for row in data:
    print(row)