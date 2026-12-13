SHOW CON_NAME;


SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')
ORDER BY object_type, object_name;


SELECT name, type, line, position, text
FROM user_errors;
