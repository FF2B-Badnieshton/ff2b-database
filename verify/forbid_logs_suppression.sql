-- Verify ff2b_db:forbid_logs_suppression on pg

BEGIN;

SELECT 1/count(*) FROM pg_trigger
WHERE tgrelid = 'audit.logs'::regclass
  AND tgname IN ('logs_append_only', 'logs_no_truncate')
HAVING count(*) = 2;

ROLLBACK;
