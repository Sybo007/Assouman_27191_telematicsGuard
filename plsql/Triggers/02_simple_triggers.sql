CREATE OR REPLACE TRIGGER trg_maint_restrict_dml
BEFORE INSERT OR UPDATE OR DELETE ON maintenance_tickets
FOR EACH ROW
DECLARE
    v_op     VARCHAR2(10);
    v_status VARCHAR2(20);
BEGIN
    v_op := CASE
                WHEN INSERTING THEN 'INSERT'
                WHEN UPDATING  THEN 'UPDATE'
                WHEN DELETING  THEN 'DELETE'
            END;

    v_status := fn_is_restricted_day(SYSDATE);

    IF v_status IN ('WEEKDAY', 'HOLIDAY') THEN
        sp_log_audit('MAINTENANCE_TICKETS', v_op, 'DENIED', 'Blocked: ' || v_status);
        RAISE_APPLICATION_ERROR(-20102, 'DML operation (' || v_op || ') on MAINTENANCE_TICKETS is denied on a ' || v_status || '.');
    ELSE
        sp_log_audit('MAINTENANCE_TICKETS', v_op, 'ALLOWED', 'Weekend/Non-holiday DML permitted');
    END IF;
END;
/