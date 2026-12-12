-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
CREATE OR REPLACE PROCEDURE sp_resolve_alert (
    p_in_alert_id IN alerts.alert_id%TYPE,
    p_in_notes    IN alerts.resolution_notes%TYPE
) AS
    v_status          alerts.status%TYPE;
    e_already_closed  EXCEPTION;
BEGIN
    SELECT status INTO v_status
    FROM alerts
    WHERE alert_id = p_in_alert_id;

    IF v_status = 'RESOLVED' THEN
        RAISE e_already_closed;
    END IF;

    UPDATE alerts
    SET status = 'RESOLVED',
        resolution_notes = p_in_notes,
        resolved_at = SYSTIMESTAMP
    WHERE alert_id = p_in_alert_id;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20007, 'Alert ID ' || p_in_alert_id || ' not found.');
    WHEN e_already_closed THEN
        RAISE_APPLICATION_ERROR(-20008, 'Alert ID ' || p_in_alert_id || ' is already resolved.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'Unexpected error resolving alert: ' || SQLERRM);
END sp_resolve_alert;
/