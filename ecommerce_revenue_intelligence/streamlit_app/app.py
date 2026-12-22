
import streamlit as st
import pandas as pd
import plotly.express as px

from bigquery_client import get_revenue_attribution


# --------------------------------------------------
# 1. PAGE CONFIGURATION
# --------------------------------------------------

st.set_page_config(
    page_title="Revenue Attribution Intelligence",
    page_icon="📊",
    layout="wide"
)

st.title("📊 Revenue Attribution Intelligence")
st.caption("E-Commerce | Marketing Performance | Revenue Attribution")


# --------------------------------------------------
# 2. LOAD DATA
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
# 3. PREPARE DATA
# --------------------------------------------------

revenue_columns = {
    "First Touch": "first_touch_attributed_revenue",
    "Last Touch": "last_touch_attributed_revenue",
    "Linear": "linear_attributed_revenue",
    "Position Based": "position_based_attributed_revenue"
}

for column in revenue_columns.values():
    df[column] = pd.to_numeric(df[column], errors="coerce").fillna(0)

for column in ["attributed_orders", "attributed_customers", "total_touchpoints"]:
    df[column] = pd.to_numeric(df[column], errors="coerce").fillna(0)

df["currency"] = df["currency"].fillna("Unknown")
df["campaign_channel"] = df["campaign_channel"].fillna("Unknown")
df["campaign_name"] = df["campaign_name"].fillna("Unknown")


# --------------------------------------------------
# 4. SIDEBAR FILTERS
# --------------------------------------------------

st.sidebar.header("Dashboard Filters")

currencies = sorted(df["currency"].unique())

selected_currency = st.sidebar.selectbox(
    "Select Currency",
    currencies
)

filtered_df = df[df["currency"] == selected_currency].copy()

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

if filtered_df.empty:
    st.warning("No data available for the selected filters.")
    st.stop()


# --------------------------------------------------
# 5. KPI METRICS
# --------------------------------------------------

st.subheader("Attribution Overview")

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
# 6. ATTRIBUTION MODEL COMPARISON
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

st.plotly_chart(fig, use_container_width=True)


# --------------------------------------------------
# 7. CAMPAIGN PERFORMANCE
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
    .sort_values(selected_revenue_column, ascending=False)
)

fig_campaign = px.bar(
    campaign_df,
    x="campaign_name",
    y=selected_revenue_column,
    color="campaign_channel",
    title=f"Campaign Revenue - {model_choice}",
    labels={
        selected_revenue_column: f"Attributed Revenue ({selected_currency})",
        "campaign_name": "Campaign"
    }
)

fig_campaign.update_layout(
    xaxis_tickangle=-45
)

st.plotly_chart(fig_campaign, use_container_width=True)


# --------------------------------------------------
# 8. ATTRIBUTION COMPARISON TABLE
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
# 9. SUMMARY
# --------------------------------------------------

st.subheader("Dashboard Summary")

st.write(f"**Campaigns displayed:** {filtered_df['campaign_id'].nunique()}")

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
