
import sys
from pathlib import Path

import streamlit as st
import pandas as pd
import plotly.express as px

# --------------------------------------------------
# 1. PROJECT IMPORTS
# --------------------------------------------------

# Project root:
# E-commerce-Analytics-Revenue-Intelligence-Platform

PROJECT_ROOT = Path(__file__).resolve().parents[2]

if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from bigquery_client import get_revenue_attribution
from ai_agent.revenue_agent import ask_revenue_agent


# --------------------------------------------------
# 2. PAGE CONFIGURATION
# --------------------------------------------------

st.set_page_config(
    page_title="Revenue Attribution Intelligence",
    page_icon="📊",
    layout="wide"
)

st.title("📊 Revenue Attribution Intelligence")
st.caption(
    "E-Commerce | Marketing Performance | Revenue Attribution"
)


# --------------------------------------------------
# 3. LOAD DATA
# --------------------------------------------------

@st.cache_data(ttl=300)
def load_data():
    return get_revenue_attribution()


try:
    df = load_data()

except Exception as e:
    st.error("Unable to load attribution data from BigQuery.")
    st.exception(e)
    st.stop()


if df.empty:
    st.warning("No attribution data available.")
    st.stop()


# --------------------------------------------------
# 4. PREPARE DATA
# --------------------------------------------------

revenue_columns = {
    "First Touch": "first_touch_attributed_revenue",
    "Last Touch": "last_touch_attributed_revenue",
    "Linear": "linear_attributed_revenue",
    "Position Based": "position_based_attributed_revenue"
}

for column in revenue_columns.values():
    df[column] = pd.to_numeric(
        df[column],
        errors="coerce"
    ).fillna(0)

for column in [
    "attributed_orders",
    "attributed_customers",
    "total_touchpoints"
]:
    df[column] = pd.to_numeric(
        df[column],
        errors="coerce"
    ).fillna(0)

df["currency"] = df["currency"].fillna("Unknown")
df["campaign_channel"] = df["campaign_channel"].fillna("Unknown")
df["campaign_name"] = df["campaign_name"].fillna("Unknown")


# --------------------------------------------------
# 5. SIDEBAR FILTERS
# --------------------------------------------------

st.sidebar.header("Dashboard Filters")

currencies = sorted(df["currency"].unique())

selected_currency = st.sidebar.selectbox(
    "Select Currency",
    currencies
)

filtered_df = df[
    df["currency"] == selected_currency
].copy()

channels = sorted(filtered_df["campaign_channel"].unique())

selected_channels = st.sidebar.multiselect(
    "Select Marketing Channels",
    channels,
    default=channels
)

filtered_df = filtered_df[
    filtered_df["campaign_channel"].isin(selected_channels)
]

campaigns = sorted(filtered_df["campaign_name"].unique())

selected_campaigns = st.sidebar.multiselect(
    "Select Campaigns",
    campaigns,
    default=campaigns
)

filtered_df = filtered_df[
    filtered_df["campaign_name"].isin(selected_campaigns)
]


# --------------------------------------------------
# 6. ATTRIBUTION OVERVIEW
# --------------------------------------------------

st.subheader("Attribution Overview")

if filtered_df.empty:

    st.warning("No data available for the selected filters.")

else:

    totals = {
        name: filtered_df[column].sum()
        for name, column in revenue_columns.items()
    }

    kpi1, kpi2, kpi3, kpi4 = st.columns(4)

    kpi1.metric(
        "First-Touch Revenue",
        f"{selected_currency} {totals['First Touch']:,.2f}"
    )

    kpi2.metric(
        "Last-Touch Revenue",
        f"{selected_currency} {totals['Last Touch']:,.2f}"
    )

    kpi3.metric(
        "Linear Revenue",
        f"{selected_currency} {totals['Linear']:,.2f}"
    )

    kpi4.metric(
        "Position-Based Revenue",
        f"{selected_currency} {totals['Position Based']:,.2f}"
    )

    st.divider()


    # --------------------------------------------------
    # 7. ATTRIBUTION MODEL COMPARISON
    # --------------------------------------------------

    st.subheader("Revenue by Attribution Model")

    comparison_df = pd.DataFrame({
        "Attribution Model": list(totals.keys()),
        "Attributed Revenue": list(totals.values())
    })

    fig = px.bar(
        comparison_df,
        x="Attribution Model",
        y="Attributed Revenue",
        text_auto=".2s",
        title="Comparison of Four Attribution Models"
    )

    fig.update_layout(
        yaxis_title=f"Attributed Revenue ({selected_currency})",
        xaxis_title="Attribution Model",
        showlegend=False
    )

    st.plotly_chart(
        fig,
        use_container_width=True
    )


    # --------------------------------------------------
    # 8. CAMPAIGN PERFORMANCE
    # --------------------------------------------------

    st.subheader("Campaign-Level Attribution")

    model_choice = st.selectbox(
        "Choose Attribution Model",
        list(revenue_columns.keys())
    )

    selected_revenue_column = revenue_columns[model_choice]

    campaign_df = (
        filtered_df.groupby(
            ["campaign_name", "campaign_channel"],
            as_index=False
        )[selected_revenue_column]
        .sum()
        .sort_values(
            selected_revenue_column,
            ascending=False
        )
    )

    fig_campaign = px.bar(
        campaign_df,
        x="campaign_name",
        y=selected_revenue_column,
        color="campaign_channel",
        title=f"Campaign Revenue - {model_choice}",
        labels={
            selected_revenue_column:
                f"Attributed Revenue ({selected_currency})",
            "campaign_name": "Campaign"
        }
    )

    fig_campaign.update_layout(
        xaxis_tickangle=-45
    )

    st.plotly_chart(
        fig_campaign,
        use_container_width=True
    )


    # --------------------------------------------------
    # 9. ATTRIBUTION COMPARISON TABLE
    # --------------------------------------------------

    st.subheader("Campaign Attribution Comparison")

    display_columns = [
        "campaign_id",
        "campaign_name",
        "campaign_channel",
        "campaign_platform",
        "currency",
        "attributed_orders",
        "attributed_customers",
        "total_touchpoints",
        "first_touch_attributed_revenue",
        "last_touch_attributed_revenue",
        "linear_attributed_revenue",
        "position_based_attributed_revenue"
    ]

    st.dataframe(
        filtered_df[display_columns],
        use_container_width=True,
        hide_index=True
    )


    # --------------------------------------------------
    # 10. DASHBOARD SUMMARY
    # --------------------------------------------------

    st.subheader("Dashboard Summary")

    st.write(
        f"**Campaigns displayed:** "
        f"{filtered_df['campaign_id'].nunique()}"
    )

    st.write(
        f"**Attributed order credits:** "
        f"{filtered_df['attributed_orders'].sum():,.2f}"
    )

    st.write(
        f"**Attributed customers:** "
        f"{filtered_df['attributed_customers'].sum():,.2f}"
    )

    st.write(
        f"**Total touchpoints:** "
        f"{filtered_df['total_touchpoints'].sum():,.0f}"
    )

    st.caption(
        "Revenue attribution is calculated in dbt and BigQuery. "
        "This dashboard presents the existing model outputs."
    )


# --------------------------------------------------
# 11. AI REVENUE ANALYST
# --------------------------------------------------

st.divider()

st.header("🤖 AI Revenue Analyst")

st.write(
    "Ask questions about your e-commerce business. "
    "The AI analyst can retrieve relevant information "
    "from your BigQuery revenue models."
)

st.info(
    "Available analysis: Revenue metrics, daily trends, "
    "product performance, campaign performance and "
    "revenue attribution."
)


# Initialise chat history
if "revenue_chat_history" not in st.session_state:
    st.session_state.revenue_chat_history = []


# Clear conversation button
if st.button("Clear conversation"):

    st.session_state.revenue_chat_history = []

    st.rerun()


# Display conversation history
for message in st.session_state.revenue_chat_history:

    with st.chat_message(message["role"]):

        st.markdown(message["content"])


# Chat input
question = st.chat_input(
    "Ask something about your revenue..."
)


# Process new question
if question:

    st.session_state.revenue_chat_history.append({
        "role": "user",
        "content": question
    })

    with st.chat_message("user"):
        st.markdown(question)


    # Generate AI response
    with st.chat_message("assistant"):

        with st.spinner(
            "Connecting to BigQuery and analysing your data..."
        ):

            try:

                answer = ask_revenue_agent(question)

                if not answer:
                    answer = "The AI analyst did not return an answer."

                st.markdown(answer)

                st.session_state.revenue_chat_history.append({
                    "role": "assistant",
                    "content": answer
                })

            except Exception as e:

                error_message = (
                    f"Unable to generate the AI analysis: {str(e)}"
                )

                st.error(error_message)

                st.session_state.revenue_chat_history.append({
                    "role": "assistant",
                    "content": error_message
                })


# --------------------------------------------------
# 12. FOOTER
# --------------------------------------------------

st.divider()

st.caption(
    "E-Commerce Revenue Intelligence Platform | "
    "Powered by dbt, Google BigQuery, Python, Streamlit and Gemini"
)
