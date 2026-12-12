-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- ============================================================================
-- 1. Confirm current PDB name for screenshot evidence
SHOW CON_NAME;

-- 2. Verify all Phase V objects are VALID
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')
ORDER BY object_type, object_name;

-- 3. Confirm zero compilation errors
SELECT name, type, line, position, text
FROM user_errors;