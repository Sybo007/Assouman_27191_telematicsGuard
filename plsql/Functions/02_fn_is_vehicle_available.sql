-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_get_vehicle_status (
    p_in_vehicle_id IN vehicles.vehicle_id%TYPE
) RETURN vehicles.status%TYPE AS
    v_status vehicles.status%TYPE;
BEGIN
    SELECT status INTO v_status
    FROM vehicles
    WHERE vehicle_id = p_in_vehicle_id;

    RETURN v_status;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'UNKNOWN';
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(-20012, 'Data integrity error: duplicate vehicle ID.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error looking up vehicle status: ' || SQLERRM);
END fn_get_vehicle_status;
/