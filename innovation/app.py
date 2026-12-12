# ============================================================================
# Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
# Phase VII - Innovation: Live Streamlit Fleet & Security Monitor
# ============================================================================
import os
import oracledb
import pandas as pd
import streamlit as st

st.set_page_config(page_title="TelematicsGuard Live", layout="wide")
st.title("TelematicsGuard — Live Fleet, Telemetry & Audit Monitor")

# Sidebar connection settings (no hardcoded secrets)
st.sidebar.header("Oracle PDB Connection")
db_user = st.sidebar.text_input("Username", value="TGUARD_ADMIN")
db_pass = st.sidebar.text_input("Password", type="password", value=os.getenv("TGUARD_PWD", ""))
db_dsn  = st.sidebar.text_input("DSN", value="localhost:1521/C_27191_ASSOUMAN_TGUARD_DB")

def get_conn():
    return oracledb.connect(user=db_user, password=db_pass, dsn=db_dsn)

if not db_pass:
    st.info("Enter your Oracle PDB password in the sidebar to connect live.")
    st.stop()

try:
    conn = get_conn()
    st.sidebar.success("Connected to C_27191_ASSOUMAN_TGUARD_DB")

    # Top KPIs
    col1, col2, col3, col4 = st.columns(4)
    kpi_df = pd.read_sql("""
        SELECT
            (SELECT COUNT(*) FROM vehicles) AS total_vehicles,
            (SELECT pkg_telematics_mgr.fn_get_fleet_active_count FROM dual) AS active_vehicles,
            (SELECT COUNT(*) FROM alerts WHERE status = 'OPEN') AS open_alerts,
            (SELECT COUNT(*) FROM audit_log WHERE result = 'DENIED') AS denied_attempts
        FROM dual
    """, conn)

    col1.metric("Total Vehicles", int(kpi_df["TOTAL_VEHICLES"][0]))
    col2.metric("Active Vehicles", int(kpi_df["ACTIVE_VEHICLES"][0]))
    col3.metric("Open Alerts", int(kpi_df["OPEN_ALERTS"][0]))
    col4.metric("Denied DML Attempts", int(kpi_df["DENIED_ATTEMPTS"][0]))

    tab1, tab2, tab3 = st.tabs(["Fleet Risk & Telemetry", "Register Vehicle (Rule Test)", "Security Audit Log"])

    with tab1:
        st.subheader("Live Fleet Risk Ranking (Window Function Query)")
        risk_df = pd.read_sql("""
            SELECT v.vehicle_id, v.plate_number, v.model, v.status,
                   COUNT(a.alert_id) AS total_alerts,
                   NVL(SUM(CASE WHEN a.severity = 'HIGH' THEN 1 ELSE 0 END), 0) AS high_alerts
            FROM vehicles v
            LEFT JOIN alerts a ON v.vehicle_id = a.vehicle_id
            GROUP BY v.vehicle_id, v.plate_number, v.model, v.status
            ORDER BY high_alerts DESC, total_alerts DESC
        """, conn)
        st.dataframe(risk_df, use_container_width=True)

    with tab2:
        st.subheader("Register New Vehicle (Calls PL/SQL Procedure)")
        st.caption("Business rules are enforced in Oracle PL/SQL: weekdays/holidays will be blocked by trg_vehicles_compound_audit.")
        with st.form("reg_form"):
            plate = st.text_input("Plate Number", value="RAD 555 K")
            model = st.text_input("Model", value="Toyota Land Cruiser")
            year  = st.number_input("Manufacture Year", min_value=1990, max_value=2026, value=2024)
            submitted = st.form_submit_button("Register Vehicle")

            if submitted:
                try:
                    cur = conn.cursor()
                    out_id = cur.var(oracledb.NUMBER)
                    cur.callproc("sp_register_vehicle", [plate, model, int(year), out_id])
                    conn.commit()
                    st.success(f"Vehicle registered! New ID: {int(out_id.getvalue())}")
                except oracledb.DatabaseError as e:
                    err, = e.args
                    st.error(f"Blocked by Oracle PL/SQL Trigger: {err.message}")

    with tab3:
        st.subheader("Live Security Audit Log (ALLOWED vs DENIED)")
        audit_df = pd.read_sql("""
            SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
                   table_name, operation, result, details
            FROM audit_log
            ORDER BY audit_id DESC
        """, conn)
        st.dataframe(audit_df, use_container_width=True)

    conn.close()
except Exception as ex:
    st.error(f"Connection error: {ex}")