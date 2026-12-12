-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE PACKAGE BODY pkg_telematics_mgr AS

    -- ========================================================================
    -- PRIVATE HELPER (Hidden from external callers)
    -- ========================================================================
    PROCEDURE sp_internal_create_alert (
        p_in_vehicle_id IN alerts.vehicle_id%TYPE,
        p_in_alert_type IN alerts.alert_type%TYPE,
        p_in_severity   IN alerts.severity%TYPE
    ) IS
    BEGIN
        INSERT INTO alerts (vehicle_id, alert_type, severity, alert_timestamp, status)
        VALUES (p_in_vehicle_id, p_in_alert_type, p_in_severity, SYSTIMESTAMP, 'OPEN');
    END sp_internal_create_alert;

    -- ========================================================================
    -- PUBLIC: Ingest Telemetry & Auto-Alert
    -- ========================================================================
    PROCEDURE sp_ingest_telemetry (
        p_in_vehicle_id  IN  telemetry_logs.vehicle_id%TYPE,
        p_in_speed_kmh   IN  telemetry_logs.speed_kmh%TYPE,
        p_in_engine_temp IN  telemetry_logs.engine_temp%TYPE,
        p_in_odometer    IN  telemetry_logs.odometer_reading%TYPE,
        p_out_alert_flag OUT VARCHAR2
    ) IS
        v_status          vehicles.status%TYPE;
        e_negative_metric EXCEPTION;
    BEGIN
        IF p_in_speed_kmh < 0 OR p_in_odometer < 0 THEN
            RAISE e_negative_metric;
        END IF;

        SELECT status INTO v_status
        FROM vehicles
        WHERE vehicle_id = p_in_vehicle_id;

        INSERT INTO telemetry_logs (vehicle_id, log_timestamp, speed_kmh, engine_temp, odometer_reading)
        VALUES (p_in_vehicle_id, SYSTIMESTAMP, p_in_speed_kmh, p_in_engine_temp, p_in_odometer);

        p_out_alert_flag := 'N';

        IF p_in_speed_kmh > c_speed_limit THEN
            sp_internal_create_alert(p_in_vehicle_id, 'OVERSPEED', 'HIGH');
            p_out_alert_flag := 'Y';
        ELSIF p_in_engine_temp > c_temp_limit THEN
            sp_internal_create_alert(p_in_vehicle_id, 'OVERHEAT', 'HIGH');
            p_out_alert_flag := 'Y';
        END IF;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20003, 'Vehicle ID ' || p_in_vehicle_id || ' not found.');
        WHEN e_negative_metric THEN
            RAISE_APPLICATION_ERROR(-20004, 'Speed and odometer cannot be negative.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'Package ingest error: ' || SQLERRM);
    END sp_ingest_telemetry;

    -- ========================================================================
    -- PUBLIC: Bulk Escalate Stale Open Alerts (Explicit Cursor + BULK COLLECT + FORALL)
    -- ========================================================================
    PROCEDURE sp_bulk_escalate_open_alerts (
        p_in_days_old    IN  NUMBER DEFAULT 7,
        p_out_escalated  OUT NUMBER
    ) IS
        CURSOR c_stale_alerts IS
            SELECT alert_id
            FROM alerts
            WHERE status = 'OPEN'
              AND severity != 'CRITICAL'
              AND alert_timestamp < SYSTIMESTAMP - NUMTODSINTERVAL(p_in_days_old, 'DAY');

        TYPE t_alert_id_tab IS TABLE OF alerts.alert_id%TYPE;
        v_alert_ids t_alert_id_tab;
    BEGIN
        OPEN c_stale_alerts;
        FETCH c_stale_alerts BULK COLLECT INTO v_alert_ids;
        CLOSE c_stale_alerts;

        p_out_escalated := v_alert_ids.COUNT;

        IF v_alert_ids.COUNT > 0 THEN
            FORALL i IN 1 .. v_alert_ids.COUNT
                UPDATE alerts
                SET severity = 'CRITICAL'
                WHERE alert_id = v_alert_ids(i);
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            IF c_stale_alerts%ISOPEN THEN
                CLOSE c_stale_alerts;
            END IF;
            RAISE_APPLICATION_ERROR(-20099, 'Bulk escalation error: ' || SQLERRM);
    END sp_bulk_escalate_open_alerts;

    -- ========================================================================
    -- PUBLIC: Fleet Active Vehicle Count
    -- ========================================================================
    FUNCTION fn_get_fleet_active_count RETURN NUMBER IS
        v_count NUMBER := 0;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM vehicles
        WHERE status = 'ACTIVE';

        RETURN v_count;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'Error counting active vehicles: ' || SQLERRM);
    END fn_get_fleet_active_count;

END pkg_telematics_mgr;
/