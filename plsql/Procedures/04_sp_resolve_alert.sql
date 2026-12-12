-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE PROCEDURE sp_complete_maintenance (
    p_in_ticket_id       IN  maintenance_tickets.ticket_id%TYPE,
    p_out_vehicle_status OUT vehicles.status%TYPE
) AS
    v_vehicle_id         maintenance_tickets.vehicle_id%TYPE;
    v_ticket_status      maintenance_tickets.status%TYPE;
    e_already_completed  EXCEPTION;
BEGIN
    SELECT vehicle_id, status
    INTO v_vehicle_id, v_ticket_status
    FROM maintenance_tickets
    WHERE ticket_id = p_in_ticket_id
    FOR UPDATE;

    IF v_ticket_status = 'COMPLETED' THEN
        RAISE e_already_completed;
    END IF;

    UPDATE maintenance_tickets
    SET status = 'COMPLETED'
    WHERE ticket_id = p_in_ticket_id;

    UPDATE vehicles
    SET status = 'ACTIVE'
    WHERE vehicle_id = v_vehicle_id
    RETURNING status INTO p_out_vehicle_status;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20009, 'Maintenance ticket ID ' || p_in_ticket_id || ' not found.');
    WHEN e_already_completed THEN
        RAISE_APPLICATION_ERROR(-20010, 'Maintenance ticket ID ' || p_in_ticket_id || ' is already completed.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Unexpected error completing maintenance: ' || SQLERRM);
END sp_complete_maintenance;
/