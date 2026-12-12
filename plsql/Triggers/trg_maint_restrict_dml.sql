-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- Phase VI - Step 2b: Compound Trigger on VEHICLES
-- ============================================================================

CREATE OR REPLACE TRIGGER trg_vehicles_compound_audit
FOR INSERT OR UPDATE OR DELETE ON vehicles
COMPOUND TRIGGER

    v_op         VARCHAR2(10);
    v_day_status VARCHAR2(20);
    v_row_count  NUMBER := 0;

    BEFORE STATEMENT IS
    BEGIN
        v_op := CASE
                    WHEN INSERTING THEN 'INSERT'
                    WHEN UPDATING  THEN 'UPDATE'
                    WHEN DELETING  THEN 'DELETE'
                END;

        v_day_status := fn_is_restricted_day(SYSDATE);
        v_row_count  := 0;

        IF v_day_status IN ('WEEKDAY', 'HOLIDAY') THEN
            sp_log_audit('VEHICLES', v_op, 'DENIED', 'Compound trigger blocked: ' || v_day_status);
            RAISE_APPLICATION_ERROR(-20103, 'DML operation (' || v_op || ') on VEHICLES is denied on a ' || v_day_status || '.');
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        v_row_count := v_row_count + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        sp_log_audit('VEHICLES', v_op, 'ALLOWED', 'Rows affected: ' || v_row_count);
    END AFTER STATEMENT;

END trg_vehicles_compound_audit;
/