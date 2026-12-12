-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_calc_vehicle_risk_score (
    p_in_vehicle_id IN vehicles.vehicle_id%TYPE
) RETURN NUMBER AS
    v_total_alerts NUMBER := 0;
    v_high_alerts  NUMBER := 0;
    v_risk_score   NUMBER := 0;
    v_exists       NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_exists
    FROM vehicles
    WHERE vehicle_id = p_in_vehicle_id;

    IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'Vehicle ID ' || p_in_vehicle_id || ' not found.');
    END IF;

    SELECT COUNT(*),
           NVL(SUM(CASE WHEN severity = 'HIGH' THEN 1 ELSE 0 END), 0)
    INTO v_total_alerts, v_high_alerts
    FROM alerts
    WHERE vehicle_id = p_in_vehicle_id;

    v_risk_score := LEAST(100, (v_total_alerts * 5) + (v_high_alerts * 15));
    RETURN v_risk_score;

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error calculating risk score: ' || SQLERRM);
END fn_calc_vehicle_risk_score;
/