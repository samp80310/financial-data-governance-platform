
import os

import pandas as pd
import plotly.express as px
import psycopg
import streamlit as st
from dotenv import load_dotenv

load_dotenv()

st.set_page_config(
    page_title="Financial Data Governance Dashboard",
    page_icon="🏦",
    layout="wide"
)


@st.cache_data(ttl=30)
def get_dashboard_data():

    connection = psycopg.connect(
        host="localhost",
        port=os.getenv("POSTGRES_PORT", "5435"),
        dbname=os.getenv("POSTGRES_DB"),
        user=os.getenv("POSTGRES_USER"),
        password=os.getenv("POSTGRES_PASSWORD")
    )

    try:
        assets = pd.read_sql_query(
            """
            SELECT asset_id, asset_name, source_system,
                   business_owner, data_classification
            FROM governance.data_asset_register
            ORDER BY asset_id
            """,
            connection
        )

        rules = pd.read_sql_query(
            """
            SELECT rule_id, rule_name, asset_name,
                   quality_dimension, severity, is_active
            FROM governance.data_quality_rules
            ORDER BY rule_id
            """,
            connection
        )

        results = pd.read_sql_query(
            """
            SELECT result_id, rule_id, asset_name,
                   column_name, quality_dimension,
                   total_records, passed_records,
                   failed_records, execution_status,
                   execution_timestamp, failure_details
            FROM governance.data_quality_results
            ORDER BY result_id
            """,
            connection
        )

        
        # Customer master data
        customers = pd.read_sql_query(
            """
            SELECT customer_id, customer_name, email,
                   phone_number, customer_type,
                   customer_status, country
            FROM master_data.customer_master
            ORDER BY customer_id
            """,
            connection
        )

        # Customer data quality results
        customer_dq = pd.read_sql_query(
            """
            SELECT result_id, execution_id, customer_id,
                   rule_name, quality_dimension, severity,
                   validation_status, issue_description,
                   execution_timestamp
            FROM master_data.customer_dq_results
            ORDER BY result_id DESC
            """,
            connection
        )

        # Customer DQ execution history
        customer_executions = pd.read_sql_query(
            """
            SELECT execution_id, execution_name,
                   execution_status, total_records,
                   total_checks, passed_checks, failed_checks,
                   started_at, completed_at
            FROM master_data.dq_execution_audit
            WHERE execution_name = 'CUSTOMER_MASTER_DQ_VALIDATION'
            ORDER BY execution_id ASC
            """,
            connection
        )

        return (
            assets, rules, results,
            customers, customer_dq, customer_executions
        )

    finally:
        connection.close()


   

st.title("🏦 Financial Data Governance Platform")
st.caption("Data Asset Management | Data Quality Monitoring")

try:
    assets, rules, results, customers, customer_dq, customer_executions = get_dashboard_data()

    # Calculate dashboard metrics
    total_assets = len(assets)
    active_rules = int(rules["is_active"].sum())

    total_checks = int(results["total_records"].sum())
    passed_checks = int(results["passed_records"].sum())
    failed_checks = int(results["failed_records"].sum())

    quality_score = (
        passed_checks / total_checks * 100
        if total_checks > 0 else 0
    )

    # KPI cards
    col1, col2, col3, col4 = st.columns(4)

    col1.metric("Registered Data Assets", total_assets)
    col2.metric("Active Quality Rules", active_rules)
    col3.metric("Quality Pass Rate", f"{quality_score:.2f}%")
    col4.metric("Failed Checks", failed_checks)

    st.divider()

    # Quality summary
    st.subheader("Data Quality Summary")

    col1, col2 = st.columns(2)

    with col1:
        summary = pd.DataFrame({
            "Status": ["Passed", "Failed"],
            "Records": [passed_checks, failed_checks]
        })

        fig = px.pie(
            summary,
            names="Status",
            values="Records",
            title="Passed vs Failed Quality Checks",
            hole=0.45
        )

        st.plotly_chart(fig, use_container_width=True)

    with col2:
        if not results.empty:
            dimension_summary = (
                results.groupby("quality_dimension")[
                    ["passed_records", "failed_records"]
                ]
                .sum()
                .reset_index()
            )

            dimension_summary = dimension_summary.melt(
                id_vars="quality_dimension",
                value_vars=["passed_records", "failed_records"],
                var_name="Result",
                value_name="Records"
            )

            fig = px.bar(
                dimension_summary,
                x="quality_dimension",
                y="Records",
                color="Result",
                barmode="group",
                title="Quality Results by Dimension"
            )

            st.plotly_chart(fig, use_container_width=True)

    st.divider()

    # Registered assets
    st.subheader("Registered Data Assets")
    st.dataframe(assets, use_container_width=True, hide_index=True)

    # Quality rules
    st.subheader("Data Quality Rules")
    st.dataframe(rules, use_container_width=True, hide_index=True)

    # Execution history
    st.subheader("Data Quality Execution History")
    st.dataframe(results, use_container_width=True, hide_index=True)

    # Failed quality results
    st.subheader("Failed Quality Checks")

    failed_results = results[
        results["execution_status"] == "FAILED"
    ]

    if not failed_results.empty:
        st.dataframe(
            failed_results,
            use_container_width=True,
            hide_index=True
        )
    else:
        st.success("No failed quality checks found.")
   # Customer Master Data Governance
    st.divider()
    st.header("Customer Master Data Governance")

    customer_total = len(customers)

    latest_execution = (
        customer_executions.iloc[0]
        if not customer_executions.empty
        else None
    )

    if latest_execution is not None:
        latest_execution_id = latest_execution["execution_id"]

        latest_results = customer_dq[
            customer_dq["execution_id"] == latest_execution_id
        ]

        total_customer_checks = len(latest_results)
        passed_customer_checks = (
            latest_results["validation_status"] == "PASS"
        ).sum()
        failed_customer_checks = (
            latest_results["validation_status"] == "FAIL"
        ).sum()

        customer_quality_score = (
            passed_customer_checks / total_customer_checks * 100
            if total_customer_checks > 0 else 0
        )
    else:
        latest_results = customer_dq.iloc[0:0]
        total_customer_checks = 0
        passed_customer_checks = 0
        failed_customer_checks = 0
        customer_quality_score = 0

    col1, col2, col3, col4 = st.columns(4)

    col1.metric("Total Customers", customer_total)
    col2.metric("Quality Checks", total_customer_checks)
    col3.metric("Customer Quality Score", f"{customer_quality_score:.2f}%")
    col4.metric("Failed Customer Checks", int(failed_customer_checks))

    st.subheader("Customer Master Records")
    st.dataframe(customers, width="stretch")

    st.subheader("Customer Data Quality Results")
    st.dataframe(latest_results, width="stretch")

    st.subheader("Customer DQ Execution History")
    st.dataframe(customer_executions, width="stretch")

    st.caption("Dashboard refreshes its cached database data every 30 seconds.")

except Exception as error:
    st.error(f"Unable to load dashboard data: {error}")
    st.info("Check that PostgreSQL is running and your .env settings are correct.")

   
