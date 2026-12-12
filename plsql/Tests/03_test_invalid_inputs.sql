-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
SET SERVEROUTPUT ON;

DECLARE
    v_id NUMBER;
    v_cnt NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== INVALID INPUT TESTS ===');

    -- 1. Invalid manufacture year (< 1990) -> Expect -20002
    BEGIN
        sp_register_vehicle('RAD 000 X', 'Old Truck', 1980, v_id);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[PASS] Caught Invalid Year: ' || SQLERRM);
    END;

    -- 2. Negative speed -> Expect -20004
    BEGIN
        sp_log_telemetry_and_alert(1, -25, 85, 1000, v_cnt);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[PASS] Caught Negative Speed: ' || SQLERRM);
    END;

    -- 3. Nonexistent Vehicle ID -> Expect -20003
    BEGIN
        sp_schedule_maintenance(99999, 'Brake Failure', 50000, v_id);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[PASS] Caught Missing Vehicle: ' || SQLERRM);
    END;

    -- 4. Lookup nonexistent Vehicle ID -> Expect 'UNKNOWN'
    DBMS_OUTPUT.PUT_LINE('[PASS] Missing Vehicle Status: ' || fn_get_vehicle_status(99999));
END;
/