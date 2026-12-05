-- Revert ff2b_db:schema_audit from pg

BEGIN;

ALTER TABLE audit.logs
SET SCHEMA "public";

COMMIT;
