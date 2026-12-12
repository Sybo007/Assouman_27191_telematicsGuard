 TelematicsGuard — Fleet Telemetry, Predictive Maintenance & Automated Compliance System

 1. Project Identity
* Project Title: TelematicsGuard — Fleet Telemetry, Predictive Maintenance & Automated Compliance System
* Student Name: Assouman
* Student ID: 27191
* Group: GROUP C
* Course: INSY 8311 — Database Development with PL/SQL (Academic Year 2026–2027, Semester I)
* Instructor:Mr Eric Maniraguha
* Pluggable Database (PDB): `C_27191_ASSOUMAN_TGUARD_DB`
* Admin Schema: `assouman_admin`

---

 2. Problem Statement & Objectives

 Problem Statement
Commercial and institutional fleet operators frequently manage vehicle registration, GPS/sensor telemetry, high-severity fault alerts, and maintenance tickets across disconnected spreadsheets or unguarded tables. Without automated database-level validation, anomaly detection, and strict DML governance, critical fleet records risk unauthorized weekday/holiday modifications, silent data corruption, and delayed maintenance responses.

 Main Objective
To design, implement, secure, and deploy a normalized Oracle PL/SQL relational database (`C_27191_ASSOUMAN_TGUARD_DB`) paired with a live interactive dashboard that automates fleet telemetry processing, risk scoring, maintenance alerting, and compliance auditing.

 Specific Objectives
1. Model the end-to-end fleet operations workflow using BPMN swimlane diagrams (Phase I).
2. Design a normalized 3NF relational schema with a comprehensive data dictionary and ERD (Phase II).
3. Provision a dedicated Oracle PDB (`C_27191_ASSOUMAN_TGUARD_DB`), tablespaces, and least-privilege user roles (Phase III).
4. Clean, validate, and bulk-load real fleet, telemetry, alert, and maintenance datasets (Phase IV).
5. Implement modular PL/SQL procedures, functions, packages, explicit cursors, and window-function analytics (Phase V).
6. Enforce weekday/holiday DML restrictions via simple and compound triggers, log all actions autonomously to `AUDIT_LOG`, benchmark queries with SQL Trace/`TKPROF`, and prevent SQL injection using bind variables (Phase VI).
7. Connect a live Python Streamlit application (`innovation/app.py`) to the real PDB without bypassing PL/SQL rules (Phase VII).

---

 3. Data Source
* Dataset Summary: Fleet vehicle master records, telemetry logs (speed, fuel level, engine temperature, GPS coordinates), fault alerts, and maintenance tickets.
* Source Link: (https://www.kaggle.com/datasets/tejalaveti2306/vehicle-maintenance-telemetry-data)
* Licence: Open Data / CC BY 4.0 (see full attribution in `data/dataset_card.md`)
* Size & Volume: Multi-table relational dataset stored in `data/raw/` and documented in [`data/dataset_card.md`](data/dataset_card.md).

---

 4. Business Process Modeling (Phase I)
* Modeling Tool: BPMN 2.0 (draw.io / Lucidchart)
* P
* Local Diagram & Notes: [`docs/business_process/`](docs/business_process/)
* Process Overview: Illustrates interactions across four swimlanes (Vehicle Telematics Unit, Fleet Operations Portal, Oracle PL/SQL Engine, and Maintenance & Audit Team) from raw telemetry ingestion to threshold alert generation, maintenance ticket creation, and automated compliance logging.

---

 5. Database Design (Phase II)
* Normalization: Structured from Unnormalized Form (UNF) through 1NF, 2NF, and 3NF to eliminate repeating groups, partial dependencies, and transitive dependencies ([`docs/design/normalization.md`](docs/design/normalization.md)).
* Core Entities: `VEHICLES`, `TELEMETRY_LOGS`, `ALERTS`, `MAINTENANCE_TICKETS`, `HOLIDAYS`, and `AUDIT_LOG`.
* Data Dictionary: [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md)
* Entity-Relationship Diagram (ERD):

![TelematicsGuard ERD](docs/design/erd.png)

---

 6. How to Run (Step-by-Step Execution Order)

 Prerequisites
* Oracle Database 26ai / 21c / 19c Free with SYSDBA access
* Oracle SQL Developer or SQL*Plus
* Python 3.11+ with `streamlit`, `oracledb`, and `pandas` (for the Phase VII innovation app)

 Step 1: Provision PDB, Tablespaces & Admin User (Phase III — Run as `SYSDBA`)
    @database/setup/01_create_pdb.sql
    @database/setup/02_tablespaces_users.sql

 Step 2: Create Tables, Constraints & Seed Data (Phases III & IV — Run as `assouman_admin`)
    @database/setup/03_create_tables.sql
    @database/setup/04_load_data.sql
    @database/setup/05_verify.sql

 Step 3: Compile PL/SQL Procedures, Functions, Package & Analytics (Phase V — Run as `assouman_admin`)
    @plsql/functions/01_functions.sql
    @plsql/procedures/01_procedures.sql
    @plsql/packages/01_pkg_telematics_mgr.sql
    @plsql/analytics/01_window_analytics.sql

 Step 4: Deploy Holidays, Audit Log, Triggers & Security Controls (Phase VI)
    -- Run as assouman_admin:
    @plsql/triggers/01_audit_and_holidays.sql
    @plsql/triggers/02_simple_triggers.sql
    @plsql/triggers/03_compound_trigger_vehicles.sql

    -- Run rule tests, SQL Trace, and security tests:
    @queries/01_audit_log_and_rule_tests.sql
    @trace/01_trace_transactions.sql
    @tests/05_security_and_sqli.sql

 Step 5: Launch the Live Innovation App (Phase VII)
    pip install streamlit oracledb pandas
    cd innovation
    python -m streamlit run app.py

Enter `assouman_admin`, `Password123`, and `localhost:1521/C_27191_ASSOUMAN_TGUARD_DB` in the sidebar.

---

 7. PL/SQL, Triggers & Security Summary
* Procedures & Functions (`plsql/`): `sp_register_vehicle`, `sp_ingest_telemetry`, `fn_get_fleet_active_count`, `fn_is_restricted_day`, and package `pkg_telematics_mgr` encapsulate validation, transaction control, and fleet risk analytics using explicit cursors and SQL window functions (`RANK()`, `DENSE_RANK()`, moving averages).
* Triggers & Autonomous Auditing (`plsql/triggers/`):
  * `trg_telemetry_restrict_dml` and `trg_maint_restrict_dml` (row-level simple triggers) and `trg_vehicles_compound_audit` (compound trigger) enforce the business rule restricting `INSERT`, `UPDATE`, and `DELETE` operations on weekdays and dates registered in `HOLIDAYS`.
  * `sp_log_audit` uses `PRAGMA AUTONOMOUS_TRANSACTION` so blocked (`DENIED`) DML attempts are permanently committed to `AUDIT_LOG` even when the main transaction rolls back with `RAISE_APPLICATION_ERROR`.
* Security & Performance (`tests/`, `trace/`):
  * Least Privilege: Read-only user `tguard_viewer` is granted `SELECT` on `VEHICLES` and `AUDIT_LOG` only; unauthorized `DELETE` attempts fail with `ORA-01031: insufficient privileges`.
  * SQL Injection Prevention: `sp_safe_find_vehicle` uses bind variables (`EXECUTE IMMEDIATE ... USING :1`), neutralizing payloads such as `' OR '1'='1` (returning `0` matches).
  * SQL Trace & `TKPROF`: Profiled heavy multi-table analytics (`TX1_ANALYTICS`) vs. lightweight function checks (`TX2_DML_CHECK`) in `trace/`.

---

 8. Innovation (`innovation/`)
* What It Does: A live web-based Fleet, Telemetry & Audit Monitor that displays real-time fleet KPIs, ranks vehicles by high-severity alert frequency, allows interactive vehicle registration via PL/SQL procedures, and streams live `ALLOWED`/`DENIED` rows from `AUDIT_LOG`.
* Tool & Version: Python 3.11, Streamlit, `python-oracledb` (Thin mode), Pandas.
* Security Integration: Connects directly to `C_27191_ASSOUMAN_TGUARD_DB` without hardcoded credentials and delegates all DML to PL/SQL stored procedures, ensuring Phase VI triggers still enforce weekday/holiday restrictions on UI actions.
* Folder & Guide: [`innovation/README.md`](innovation/README.md) | [`innovation/app.py`](innovation/app.py)

---

 9. Data Pipeline, Challenges & Future Work

 End-to-End Data Pipeline
![TelematicsGuard Data Pipeline](docs/pipeline/data_pipeline.png)

1. Data Source (Phases 0 & II): Raw fleet, telemetry, alert, and maintenance records stored in `data/raw/` and cataloged in `data/dataset_card.md`.
2. Quality Check & Design (Phase II): Null/outlier audit, normalization (`UNF → 3NF`), ERD, and data dictionary.
3. Oracle Database (Phase III): Provisioned PDB `C_27191_ASSOUMAN_TGUARD_DB`, `assouman_admin` schema, and dedicated tablespaces.
4. Cleaning & Loading (Phase IV): Data type standardization, referential constraint checks, and bulk loading into core tables.
5. Business Logic (Phase V): Modular procedures, functions, `pkg_telematics_mgr`, explicit cursors, and window-function rankings.
6. Rules, Security & Auditing (Phase VI): Simple/compound triggers checking `HOLIDAYS`, autonomous logging to `AUDIT_LOG`, least-privilege roles, and bind-variable SQLi defense.
7. Live Innovation (Phase VII): Python Streamlit dashboard (`innovation/app.py`) querying views/tables and calling PL/SQL procedures via `python-oracledb`.
8. Final Results (Phase VII): Actionable fleet risk rankings, maintenance alerts, real-time compliance audit trails, and `TKPROF` benchmarks.

 Challenges & How They Were Solved
* Preserving Audit Logs on Rolled-Back DML: Standard triggers roll back audit inserts when `RAISE_APPLICATION_ERROR` aborts a blocked weekday/holiday statement. Solved by isolating `sp_log_audit` inside a `PRAGMA AUTONOMOUS_TRANSACTION` block.
* Mutating Table Risks on Multi-Row Vehicle Updates: Tracking row counts alongside statement-level holiday checks caused mutating-table design constraints. Solved using a compound trigger (`trg_vehicles_compound_audit`) separating `BEFORE STATEMENT`, `AFTER EACH ROW`, and `AFTER STATEMENT` timing points.
* Environment & Credential Alignment: Resolving PDB service routing (`localhost:1521/C_27191_ASSOUMAN_TGUARD_DB`), Windows `PATH` execution (`python -m streamlit`), and diagnostic trace file lookup (`v$diag_info`) ensured reproducible scripts across SQL Developer, Command Prompt, and Python.

 Future Work
1. Automated Nightly Batch Scheduling (`DBMS_SCHEDULER`): Schedule automated nightly jobs to escalate unresolved `HIGH` severity alerts into overdue maintenance tickets and archive historical telemetry logs.
2. Predictive Maintenance Scoring: Integrate historical engine temperature and mileage trends to compute a predictive failure probability score per vehicle.
3. Role-Based Authentication in the Web App: Map Streamlit login sessions directly to Oracle database roles (`assouman_admin` vs. `tguard_viewer`) so UI permissions mirror database privileges end-to-end.

---

 10. References (APA 7th Edition)
* Feuerstein, S., & Pribyl, B. (2014). *Oracle PL/SQL programming* (6th ed.). O'Reilly Media.
* Maniraguha, E. (2026). *INSY 8311: Database development with PL/SQL — Capstone project guidelines (Phases I–VII)*. Adventist University of Central Africa (AUCA).
* Oracle Corporation. (2026). *Oracle Database 26ai PL/SQL language reference*. Oracle Help Center. https://docs.oracle.com/en/database/oracle/oracle-database/
* Oracle Corporation. (2026). *python-oracledb documentation (Thin and Thick modes)*. https://python-oracledb.readthedocs.io/
* Streamlit Inc. (2026). *Streamlit documentation*. https://docs.streamlit.io/