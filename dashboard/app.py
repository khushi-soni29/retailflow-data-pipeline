import streamlit as st
import snowflake.connector
import pandas as pd
import plotly.express as px

# ── Page config ───────────────────────────────────────────────
st.set_page_config(
    page_title="RetailFlow Analytics",
    page_icon="🛍️",
    layout="wide"
)

# ── Snowflake connection ───────────────────────────────────────
@st.cache_resource
def get_connection():
    return snowflake.connector.connect(
        account   = "VPTICME-PB32228",      # ← paste your account id
        user      = "soni2026",         # ← paste your username
        password  = "6uQeJMVjfqAZd3Z",         # ← paste your password
        warehouse = "RETAIL_WH",
        database  = "RETAIL_DB",
        # schema    = "MARTS"
    )

@st.cache_data(ttl=300)
def run_query(sql):
    conn = get_connection()
    return pd.read_sql(sql, conn)

# ── Load data ─────────────────────────────────────────────────
df_revenue   = run_query("SELECT * FROM RETAIL_DB.MARTS.MART_DAILY_REVENUE")
df_products  = run_query("SELECT * FROM RETAIL_DB.MARTS.MART_PRODUCT_PERFORMANCE")
df_customers = run_query("SELECT * FROM RETAIL_DB.MARTS.MART_CUSTOMER_SEGMENTS")


df_revenue.columns   = df_revenue.columns.str.lower()
df_products.columns  = df_products.columns.str.lower()
df_customers.columns = df_customers.columns.str.lower()

# ── Header ────────────────────────────────────────────────────
st.title("🛍️ RetailFlow Analytics Dashboard")
st.caption("Built with Snowflake · dbt · Streamlit")
st.divider()

# ── KPI Cards ─────────────────────────────────────────────────
total_revenue   = df_revenue["revenue"].sum()
total_orders    = df_revenue["total_orders"].sum()
total_customers = len(df_customers)
avg_order_value = df_revenue["avg_order_value"].mean()
total_returns   = df_products["total_returns"].sum()
avg_return_rate = df_products["return_rate_pct"].mean()

k1, k2, k3, k4, k5, k6 = st.columns(6)
k1.metric("💰 Total Revenue",   f"${total_revenue:,.0f}")
k2.metric("📦 Total Orders",    f"{total_orders:,.0f}")
k3.metric("👥 Customers",       f"{total_customers:,.0f}")
k4.metric("🧾 Avg Order Value", f"${avg_order_value:,.2f}")
k5.metric("↩️ Total Returns",   f"{total_returns:,.0f}")
k6.metric("📉 Avg Return Rate", f"{avg_return_rate:.1f}%")

st.divider()

# ── Row 1: Revenue trend + Donut ──────────────────────────────
c1, c2 = st.columns([2, 1])

with c1:
    st.subheader("📈 Daily Revenue by Category")
    fig = px.line(
        df_revenue.sort_values("order_date"),
        x="order_date", y="revenue", color="category",
        template="plotly_dark"
    )
    fig.update_layout(height=380, xaxis_title="Date", yaxis_title="Revenue ($)")
    st.plotly_chart(fig, use_container_width=True)

with c2:
    st.subheader("🍩 Revenue Split")
    cat_rev = df_revenue.groupby("category")["revenue"].sum().reset_index()
    fig2 = px.pie(cat_rev, names="category", values="revenue", hole=0.45, template="plotly_dark")
    fig2.update_layout(height=380)
    st.plotly_chart(fig2, use_container_width=True)

# ── Row 2: Top products + Return rate ─────────────────────────
c3, c4 = st.columns(2)

with c3:
    st.subheader("🏆 Top 10 Products by Revenue")
    top10 = df_products.nlargest(10, "total_revenue")
    fig3 = px.bar(top10, x="total_revenue", y="product_name",
                  orientation="h", color="category", template="plotly_dark",
                  text="total_revenue")
    fig3.update_traces(texttemplate="$%{text:,.0f}", textposition="outside")
    fig3.update_layout(yaxis={"categoryorder": "total ascending"}, height=420, yaxis_title="")
    st.plotly_chart(fig3, use_container_width=True)

with c4:
    st.subheader("↩️ Top 10 Products by Return Rate")
    high_ret = df_products[df_products["total_orders"] > 5].nlargest(10, "return_rate_pct")
    fig4 = px.bar(high_ret, x="return_rate_pct", y="product_name",
                  orientation="h", color="category", template="plotly_dark",
                  text="return_rate_pct")
    fig4.update_traces(texttemplate="%{text:.1f}%", textposition="outside")
    fig4.update_layout(yaxis={"categoryorder": "total ascending"}, height=420, yaxis_title="")
    st.plotly_chart(fig4, use_container_width=True)

# ── Row 3: Customer segments + Day of week ────────────────────
c5, c6 = st.columns(2)

with c5:
    st.subheader("👥 Customer Segments")
    segs = df_customers.groupby("customer_segment").size().reset_index(name="customers")
    fig5 = px.bar(segs, x="customer_segment", y="customers",
                  color="customer_segment", template="plotly_dark", text="customers")
    fig5.update_traces(textposition="outside")
    fig5.update_layout(showlegend=False, height=380)
    st.plotly_chart(fig5, use_container_width=True)

with c6:
    st.subheader("📅 Orders by Day of Week")
    day_order = ["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"]
    dow = df_revenue.groupby("order_day_of_week")["total_orders"].sum().reindex(day_order).reset_index()
    fig6 = px.bar(dow, x="order_day_of_week", y="total_orders",
                  color="total_orders", color_continuous_scale="teal",
                  template="plotly_dark", text="total_orders")
    fig6.update_traces(textposition="outside")
    fig6.update_layout(coloraxis_showscale=False, height=380)
    st.plotly_chart(fig6, use_container_width=True)

# ── Data explorer ─────────────────────────────────────────────
st.divider()
st.subheader("🔍 Data Explorer")
tab1, tab2, tab3 = st.tabs(["Revenue", "Products", "Customers"])
with tab1:
    st.dataframe(df_revenue.sort_values("order_date", ascending=False), use_container_width=True)
with tab2:
    st.dataframe(df_products.sort_values("total_revenue", ascending=False), use_container_width=True)
with tab3:
    st.dataframe(df_customers.sort_values("total_spent", ascending=False), use_container_width=True)

st.divider()
st.caption("RetailFlow Pipeline · Snowflake + dbt + Streamlit")