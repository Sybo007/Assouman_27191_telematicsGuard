TelematicsGuard — Oracle PL/SQL Fleet Telematics, Driver Safety & Predictive Maintenance System

Student Name: Assouman

Student ID: 27191

Course: INSY 8311 — Database Development with PL/SQL

Institution: Adventist University of Central Africa (AUCA)

Project Overview

TelematicsGuard is an Oracle Database-driven fleet telematics, driver safety, and predictive maintenance system. Rather than relying on flat CSV traces or proprietary SaaS cloud layers, TelematicsGuard normalizes vehicle sensor and GPS telemetry into a 3NF relational schema and enforces automated dispatch, safety scoring, and preventive maintenance rules directly inside an auditable Oracle PL/SQL core.

Repository Structure

Telematics guard/
├── data/
│   ├── dataset_card.md                                   # Dataset documentation & schema mapping
│   └── raw/
│       └── synthetic_telemetry_data-selected-columns.csv # Raw multi-vehicle telemetry dataset
├── database/
│   ├── screenshots/                                      # PDB & setup verification screenshots
│   └── setup/
│       ├── 01_create_pdb.sql                             # Pluggable Database (PDB) creation
│       ├── 02_create_user.sql                            # Schema owner & privilege grants
│       ├── 03_tablespaces.sql                            # Data & index tablespaces
│       ├── 04_archive_log.sql                            # Archive log mode configuration
│       └── 05_verify.sql                                 # Environment & object verification
├── docs/
│   ├── design/
│   │   ├── data_dictionary.md                            # Complete table & column specifications
│   │   ├── erd.drawio                                    # Editable Entity-Relationship Diagram
│   │   ├── erd.png                                       # Exported ERD image
│   │   └── normalization.md                              # 1NF -> 2NF -> 3NF normalization proof
│   ├── presentation/
│   │   └── TelematicsGuard_ Oracle PL_SQL Fleet Telematics, Driver Safety & Predictive Maintenance System.pptx
│   ├── proposal/
│   │   └── Project_Proposal.pdf                          # Phase I project proposal
│   └── research/
│       └── research_log.md                               # Literature review & domain gaps
└── README.md


Phase-by-Phase Reference

Phase I: Problem Definition & Proposal

Artifact: docs/proposal/Project_Proposal.pdf & docs/research/research_log.md

Focus: Identified gaps in existing telematics platforms (Bogacz & Krupanek, 2021; Silva Neto et al., 2019; Gurtam Wialon, 2025) and justified enforcing dispatch and maintenance compliance inside Oracle PL/SQL.

Phase II & III: Data Modeling & Normalization

Artifacts: docs/design/erd.png, docs/design/data_dictionary.md, docs/design/normalization.md, data/dataset_card.md

Focus: Normalized raw hourly telemetry (synthetic_telemetry_data-selected-columns.csv) into 3NF relational entities: VEHICLES, TELEMETRY_DEVICES, TRIPS, SENSOR_LOGS, MAINTENANCE_TICKETS, and DRIVER_SAFETY_SCORES.

Phase IV: Database Setup & Physical Implementation

Artifacts: database/setup/01_create_pdb.sql – 05_verify.sql & database/screenshots/

Execution Order:

01_create_pdb.sql — Create and open the dedicated PDB.

02_create_user.sql — Create the application user and grant roles.

03_tablespaces.sql — Provision tablespaces for telemetry and index growth.

04_archive_log.sql — Configure archive logging for recovery.

05_verify.sql — Validate tablespaces, users, and PDB status.

Phase V: PL/SQL Development (Upcoming / Target Structure)

All Phase V business logic will build directly on the Phase IV tables and follow this structure:

plsql/README.md — Answers to the 8 PL/SQL Design Questions.

plsql/procedures/ — Numbered DML procedures (IN, OUT, IN OUT parameters) for vehicle registration, telemetry logging, maintenance scheduling, and alert resolution.

plsql/functions/ — Calculation, validation, and lookup functions (e.g., driver safety score, vehicle dispatch availability, status lookup).

plsql/packages/ — pkg_telematics_mgr (spec & body) grouping related subprograms with private helpers.

plsql/analytics/ — Window-function queries (RANK(), LAG()/LEAD(), running SUM()) for safety rankings, speed/fuel trends, and cumulative maintenance costs.

tests/ & screenshots/ — Normal, boundary/edge, invalid input, and partial-failure ROLLBACK tests with PDB execution evidence.

Getting Started

Clone the repository and navigate to database/setup/.

Connect to Oracle SQL*Plus or SQL Developer as SYSDBA and run scripts 01 through 05 in numerical order.

Review docs/design/erd.png and docs/design/data_dictionary.md before executing or extending Phase V PL/SQL scripts.
