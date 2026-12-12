-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- Phase VI: Audit Log Queries & Weekday/Weekend/Holiday Tests
-- ============================================================================
SET SERVEROUTPUT ON;
SHOW CON_NAME;

-- 1. Test Weekday / Weekend / Holiday function directly
BEGIN
    DBMS_OUTPUT.PUT_LINE('Weekday (Wed 2026-12-02): ' || fn_is_restricted_day(DATE '2026-12-02'));
    DBMS_OUTPUT.PUT_LINE('Weekend (Sat 2026-12-05): ' || fn_is_restricted_day(DATE '2026-12-05'));
    DBMS_OUTPUT.PUT_LINE('Holiday (Next Month 1st): ' || fn_is_restricted_day(TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM')));
END;
/

-- 2. Test Live DML on a Weekday (expect ORA-20103 DENIED + logged)
BEGIN
    INSERT INTO vehicles (plate_number, model, manufacture_year, status)
    VALUES ('RAD 888 W', 'Test Truck', 2024, 'ACTIVE');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('INSERT Blocked: ' || SQLERRM);
END;
/

BEGIN
    UPDATE vehicles SET status = 'MAINTENANCE' WHERE ROWNUM = 1;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('UPDATE Blocked: ' || SQLERRM);
END;
/

BEGIN
    DELETE FROM vehicles WHERE ROWNUM = 1;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('DELETE Blocked: ' || SQLERRM);
END;
/

-- 3. Query AUDIT_LOG to prove DENIED attempts were still saved
SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       table_name, operation, result, details
FROM audit_log
ORDER BY audit_id DESC;

-- 4. Summary count by result and table
SELECT table_name, operation, result, COUNT(*) AS attempt_count
FROM audit_log
GROUP BY table_name, operation, result
ORDER BY table_name, operation;