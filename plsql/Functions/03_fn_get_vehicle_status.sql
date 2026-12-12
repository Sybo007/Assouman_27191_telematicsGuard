-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_calc_total_maint_cost (
    p_in_vehicle_id IN vehicles.vehicle_id%TYPE
) RETURN NUMBER AS
    v_total_cost NUMBER := 0;
    v_exists     NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_exists
    FROM vehicles
    WHERE vehicle_id = p_in_vehicle_id;

    IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'Vehicle ID ' || p_in_vehicle_id || ' not found.');
    END IF;

    SELECT NVL(SUM(estimated_cost), 0)
    INTO v_total_cost
    FROM maintenance_tickets
    WHERE vehicle_id = p_in_vehicle_id;

    RETURN v_total_cost;

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Error calculating maintenance cost: ' || SQLERRM);
END fn_calc_total_maint_cost;
/