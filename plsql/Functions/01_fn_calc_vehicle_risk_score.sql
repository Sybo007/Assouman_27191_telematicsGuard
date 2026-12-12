-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_is_vehicle_available (
    p_in_vehicle_id IN vehicles.vehicle_id%TYPE
) RETURN NUMBER AS
    v_status      vehicles.status%TYPE;
    v_open_high   NUMBER := 0;
BEGIN
    SELECT status INTO v_status
    FROM vehicles
    WHERE vehicle_id = p_in_vehicle_id;

    IF v_status != 'ACTIVE' THEN
        RETURN 0;
    END IF;

    SELECT COUNT(*) INTO v_open_high
    FROM alerts
    WHERE vehicle_id = p_in_vehicle_id
      AND status = 'OPEN'
      AND severity = 'HIGH';

    IF v_open_high > 0 THEN
        RETURN 0;
    END IF;

    RETURN 1;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error validating vehicle availability: ' || SQLERRM);
END fn_is_vehicle_available;
/