-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- Phase VI: SQL Trace for Two Different Transactions
-- ============================================================================

-- Find where Oracle writes your trace files
SELECT value AS trace_file_path
FROM v$diag_info
WHERE name = 'Default Trace File';

-- TRANSACTION 1: Multi-table Join Query (Heavy Read)
ALTER SESSION SET tracefile_identifier = 'TX1_ANALYTICS';
ALTER SESSION SET sql_trace = TRUE;

SELECT v.vehicle_id, v.plate_number, COUNT(a.alert_id) AS total_alerts,
       NVL(SUM(m.estimated_cost), 0) AS total_maint_cost
FROM vehicles v
LEFT JOIN alerts a ON v.vehicle_id = a.vehicle_id
LEFT JOIN maintenance_tickets m ON v.vehicle_id = m.vehicle_id
GROUP BY v.vehicle_id, v.plate_number
ORDER BY total_alerts DESC;

ALTER SESSION SET sql_trace = FALSE;

-- TRANSACTION 2: PL/SQL Function Call (Light / Single Check)
ALTER SESSION SET tracefile_identifier = 'TX2_DML_CHECK';
ALTER SESSION SET sql_trace = TRUE;

DECLARE
    v_status VARCHAR2(20);
BEGIN
    v_status := fn_is_restricted_day(SYSDATE);
    DBMS_OUTPUT.PUT_LINE('Day check: ' || v_status);
END;
/

ALTER SESSION SET sql_trace = FALSE;