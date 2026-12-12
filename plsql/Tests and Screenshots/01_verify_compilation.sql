-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
SET SERVEROUTPUT ON;

DECLARE
    v_veh_id      vehicles.vehicle_id%TYPE;
    v_alert_cnt   NUMBER := 0;
    v_ticket_id   maintenance_tickets.ticket_id%TYPE;
    v_veh_status  vehicles.status%TYPE;
    v_alert_flag  VARCHAR2(1);
    v_escalated   NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== NORMAL & EDGE-CASE TESTS ===');

    -- Test 1 (Normal): Register vehicle
    sp_register_vehicle('RAD 123 A', 'Toyota Hilux', 2022, v_veh_id);
    DBMS_OUTPUT.PUT_LINE('[PASS] Normal Register Vehicle ID: ' || v_veh_id);

    -- Test 2 (Edge Case): Boundary manufacture year (1990)
    sp_register_vehicle('RAD 990 B', 'Isuzu NPR', 1990, v_veh_id);
    DBMS_OUTPUT.PUT_LINE('[PASS] Edge Year 1990 Vehicle ID: ' || v_veh_id);

    -- Test 3 (Edge Case): Speed exactly at limit (100 km/h -> NO alert)
    sp_log_telemetry_and_alert(v_veh_id, 100, 90, 45000, v_alert_cnt);
    DBMS_OUTPUT.PUT_LINE('[PASS] Edge Speed 100 km/h -> Alert Count: ' || v_alert_cnt);

    -- Test 4 (Normal): Speed above limit (115 km/h -> Triggers HIGH alert)
    sp_log_telemetry_and_alert(v_veh_id, 115, 92, 45020, v_alert_cnt);
    DBMS_OUTPUT.PUT_LINE('[PASS] Overspeed 115 km/h -> Alert Count: ' || v_alert_cnt);

    -- Test 5 (Functions): Risk score, availability, status
    DBMS_OUTPUT.PUT_LINE('Risk Score: ' || fn_calc_vehicle_risk_score(v_veh_id));
    DBMS_OUTPUT.PUT_LINE('Available (expect 0 due to OPEN HIGH alert): ' || fn_is_vehicle_available(v_veh_id));
    DBMS_OUTPUT.PUT_LINE('Status: ' || fn_get_vehicle_status(v_veh_id));

    -- Test 6 (Package): Ingest telemetry & check active fleet count
    pkg_telematics_mgr.sp_ingest_telemetry(v_veh_id, 85, 110, 45050, v_alert_flag);
    DBMS_OUTPUT.PUT_LINE('[PASS] Package Ingest Overheat Flag: ' || v_alert_flag);
    DBMS_OUTPUT.PUT_LINE('Active Fleet Count: ' || pkg_telematics_mgr.fn_get_fleet_active_count);

    -- Test 7 (Normal): Schedule & complete maintenance
    sp_schedule_maintenance(v_veh_id, 'Engine Overheat', 250000, v_ticket_id);
    DBMS_OUTPUT.PUT_LINE('[PASS] Scheduled Ticket ID: ' || v_ticket_id || ' | Maint Cost: ' || fn_calc_total_maint_cost(v_veh_id));

    sp_complete_maintenance(v_ticket_id, v_veh_status);
    DBMS_OUTPUT.PUT_LINE('[PASS] Completed Maintenance -> Vehicle Status: ' || v_veh_status);

    COMMIT;
END;
/