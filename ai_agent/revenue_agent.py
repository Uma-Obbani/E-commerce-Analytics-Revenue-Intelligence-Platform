
import os
import json

from dotenv import load_dotenv
from google import genai

# Import BigQuery functions from the same package
from .bigquery_tools import (
    get_revenue_metrics,
    get_daily_revenue_trend,
    get_product_performance,
    get_campaign_performance,
    get_revenue_attribution,
)


# --------------------------------------------------
# 1. GEMINI CONFIGURATION
# --------------------------------------------------

# Load API key from the main project .env file
PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

load_dotenv(os.path.join(PROJECT_ROOT, ".env"))

api_key = os.getenv("GEMINI_API_KEY")

if not api_key:
    raise ValueError(
        "GEMINI_API_KEY not found. Check your project .env file."
    )

client = genai.Client(api_key=api_key)

MODEL_NAME = "models/gemini-3.5-flash-lite"


# --------------------------------------------------
# 2. BIGQUERY TOOLS FOR GEMINI
# --------------------------------------------------

def revenue_metrics_tool() -> str:
    """Get overall revenue metrics, including orders, revenue, refunds, net revenue and average order value."""
    data = get_revenue_metrics()
    return json.dumps(data, default=str)


def daily_revenue_tool() -> str:
    """Get daily revenue, order counts, refunds and net revenue over time."""
    data = get_daily_revenue_trend()
    return json.dumps(data, default=str)


def product_performance_tool() -> str:
    """Get product performance, including units sold, product revenue, gross profit and gross margin."""
    data = get_product_performance()
    return json.dumps(data, default=str)


def campaign_performance_tool() -> str:
    """Get marketing campaign spend, impressions, clicks, CPC, CTR and CPM."""
    data = get_campaign_performance()
    return json.dumps(data, default=str)


def revenue_attribution_tool() -> str:
    """Get campaign revenue attribution using first-touch, last-touch, linear and position-based models."""
    data = get_revenue_attribution()
    return json.dumps(data, default=str)


# --------------------------------------------------
# 3. AI REVENUE ANALYST
# --------------------------------------------------

def ask_revenue_agent(question):

    response = client.models.generate_content(
        model=MODEL_NAME,

        contents=f"""
You are an experienced E-commerce Revenue Analyst.

Answer the user's business question using the BigQuery tools
available to you.

User question:
{question}

Instructions:
1. Choose the relevant tools to answer the question.
2. Use the returned BigQuery data as your evidence.
3. Include relevant figures and EUR currency.
4. Distinguish verified facts from possible explanations.
5. Never invent missing data.
6. Do not claim that a campaign caused a revenue change
   unless the data proves it.
7. If the data is insufficient, explain what is missing.
8. Recommend practical next investigations.

Structure your response clearly:
- Overview
- Key findings
- Possible explanations
- Recommended next steps
""",

        config={
            "tools": [
                revenue_metrics_tool,
                daily_revenue_tool,
                product_performance_tool,
                campaign_performance_tool,
                revenue_attribution_tool,
            ]
        },
    )

    return response.text


# --------------------------------------------------
# 4. RUN IN TERMINAL
# --------------------------------------------------

if __name__ == "__main__":

    question = input(
        "\nAsk your AI Revenue Analyst: "
    )

    print("\nConnecting to BigQuery and Gemini...")

    try:

        answer = ask_revenue_agent(question)

        print("\nAI REVENUE ANALYST")
        print("=" * 60)
        print(answer)
        print("=" * 60)

    except Exception as error:

        print("\nAn error occurred:")
        print(error)
