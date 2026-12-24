-- Revert ff2b_db:forbid_logs_suppression from pg

BEGIN;

DROP TRIGGER logs_no_truncate ON audit.logs;
DROP TRIGGER logs_append_only ON audit.logs;
DROP FUNCTION audit.logs_forbid_change();

COMMIT;


