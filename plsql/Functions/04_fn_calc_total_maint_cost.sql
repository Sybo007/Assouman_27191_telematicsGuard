-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE PACKAGE pkg_telematics_mgr AS
    -- Package Constants (avoids hardcoded magic numbers)
    c_speed_limit CONSTANT NUMBER := 100;
    c_temp_limit  CONSTANT NUMBER := 105;

    -- Public Procedures
    PROCEDURE sp_ingest_telemetry (
        p_in_vehicle_id  IN  telemetry_logs.vehicle_id%TYPE,
        p_in_speed_kmh   IN  telemetry_logs.speed_kmh%TYPE,
        p_in_engine_temp IN  telemetry_logs.engine_temp%TYPE,
        p_in_odometer    IN  telemetry_logs.odometer_reading%TYPE,
        p_out_alert_flag OUT VARCHAR2
    );

    -- Bulk processing using Explicit Cursor + BULK COLLECT + FORALL
    PROCEDURE sp_bulk_escalate_open_alerts (
        p_in_days_old    IN  NUMBER DEFAULT 7,
        p_out_escalated  OUT NUMBER
    );

    -- Public Function
    FUNCTION fn_get_fleet_active_count RETURN NUMBER;
END pkg_telematics_mgr;
/