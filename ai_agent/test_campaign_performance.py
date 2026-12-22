from bigquery_tools import get_campaign_performance

data = get_campaign_performance()

print("\nCAMPAIGN PERFORMANCE")
print("-" * 60)

for row in data:
    print(row)