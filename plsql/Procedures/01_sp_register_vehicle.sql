-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE PROCEDURE sp_log_telemetry_and_alert (
    p_in_vehicle_id     IN     telemetry_logs.vehicle_id%TYPE,
    p_in_speed_kmh      IN     telemetry_logs.speed_kmh%TYPE,
    p_in_engine_temp    IN     telemetry_logs.engine_temp%TYPE,
    p_in_odometer       IN     telemetry_logs.odometer_reading%TYPE,
    p_io_alert_count    IN OUT NUMBER
) AS
    v_status            vehicles.status%TYPE;
    c_speed_limit       CONSTANT NUMBER := 100;
    c_temp_limit        CONSTANT NUMBER := 105;
    e_negative_metric   EXCEPTION;
BEGIN
    IF p_in_speed_kmh < 0 OR p_in_odometer < 0 THEN
        RAISE e_negative_metric;
    END IF;

    -- Verify vehicle exists
    SELECT status INTO v_status
    FROM vehicles
    WHERE vehicle_id = p_in_vehicle_id;

    -- Insert telemetry log
    INSERT INTO telemetry_logs (vehicle_id, log_timestamp, speed_kmh, engine_temp, odometer_reading)
    VALUES (p_in_vehicle_id, SYSTIMESTAMP, p_in_speed_kmh, p_in_engine_temp, p_in_odometer);

    -- Trigger alert if thresholds are breached
    IF p_in_speed_kmh > c_speed_limit OR p_in_engine_temp > c_temp_limit THEN
        INSERT INTO alerts (vehicle_id, alert_type, severity, alert_timestamp, status)
        VALUES (
            p_in_vehicle_id,
            CASE WHEN p_in_speed_kmh > c_speed_limit THEN 'OVERSPEED' ELSE 'OVERHEAT' END,
            'HIGH',
            SYSTIMESTAMP,
            'OPEN'
        );
        p_io_alert_count := NVL(p_io_alert_count, 0) + 1;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Vehicle ID ' || p_in_vehicle_id || ' not found.');
    WHEN e_negative_metric THEN
        RAISE_APPLICATION_ERROR(-20004, 'Speed and odometer readings cannot be negative.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Unexpected error logging telemetry: ' || SQLERRM);
END sp_log_telemetry_and_alert;
/