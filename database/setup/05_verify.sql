SELECT name AS pdb_name, open_mode, restricted
FROM v$pdbs;


SELECT name AS cdb_name, log_mode
FROM v$database;


SELECT username, default_tablespace, temporary_tablespace, account_status
FROM dba_users
WHERE username = 'ASSOUMAN_ADMIN';


SELECT
  tablespace_name,
  ROUND(bytes / (1024 * 1024), 2) AS size_mb,
  autoextensible,
  ROUND(maxbytes / (1024 * 1024), 2) AS max_size_mb,
  file_name
FROM dba_data_files
WHERE tablespace_name IN ('TGUARD_DATA', 'TGUARD_IDX')
UNION ALL
SELECT
  tablespace_name,
  ROUND(bytes / (1024 * 1024), 2) AS size_mb,
  autoextensible,
  ROUND(maxbytes / (1024 * 1024), 2) AS max_size_mb,
  file_name
FROM dba_temp_files
WHERE tablespace_name = 'TGUARD_TEMP'
ORDER BY tablespace_name;
