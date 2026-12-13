SET SERVEROUTPUT ON;

DECLARE
    v_before_count NUMBER;
    v_after_count  NUMBER;
    v_veh_id       vehicles.vehicle_id%TYPE;
BEGIN
    SELECT COUNT(*) INTO v_before_count FROM vehicles;
    DBMS_OUTPUT.PUT_LINE('Vehicles BEFORE failed transaction: ' || v_before_count);

    SAVEPOINT sp_before_batch;


    sp_register_vehicle('RAD 777 Z', 'Mitsubishi Fuso', 2023, v_veh_id);

  
    sp_schedule_maintenance(v_veh_id, 'Battery Check', -500, v_veh_id);

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_before_batch;
        DBMS_OUTPUT.PUT_LINE('[PASS] Transaction failed and rolled back: ' || SQLERRM);
        SELECT COUNT(*) INTO v_after_count FROM vehicles;
        DBMS_OUTPUT.PUT_LINE('Vehicles AFTER rollback: ' || v_after_count);
END;
/
