-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE PROCEDURE sp_schedule_maintenance (
    p_in_vehicle_id   IN  maintenance_tickets.vehicle_id%TYPE,
    p_in_issue_type   IN  maintenance_tickets.issue_type%TYPE,
    p_in_est_cost     IN  maintenance_tickets.estimated_cost%TYPE,
    p_out_ticket_id   OUT maintenance_tickets.ticket_id%TYPE
) AS
    v_status              vehicles.status%TYPE;
    e_already_maintenance EXCEPTION;
    e_invalid_cost        EXCEPTION;
BEGIN
    IF p_in_est_cost < 0 THEN
        RAISE e_invalid_cost;
    END IF;

    SELECT status INTO v_status
    FROM vehicles
    WHERE vehicle_id = p_in_vehicle_id
    FOR UPDATE;

    IF v_status = 'MAINTENANCE' THEN
        RAISE e_already_maintenance;
    END IF;

    UPDATE vehicles
    SET status = 'MAINTENANCE'
    WHERE vehicle_id = p_in_vehicle_id;

    INSERT INTO maintenance_tickets (vehicle_id, issue_type, estimated_cost, created_at, status)
    VALUES (p_in_vehicle_id, p_in_issue_type, p_in_est_cost, SYSTIMESTAMP, 'OPEN')
    RETURNING ticket_id INTO p_out_ticket_id;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Vehicle ID ' || p_in_vehicle_id || ' does not exist.');
    WHEN e_already_maintenance THEN
        RAISE_APPLICATION_ERROR(-20005, 'Vehicle is already in MAINTENANCE.');
    WHEN e_invalid_cost THEN
        RAISE_APPLICATION_ERROR(-20006, 'Estimated cost cannot be negative.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Unexpected error scheduling maintenance: ' || SQLERRM);
END sp_schedule_maintenance;
/