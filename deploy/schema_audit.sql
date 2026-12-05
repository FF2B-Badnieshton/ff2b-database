-- Deploy ff2b_db:schema_audit to pg

BEGIN;

ALTER TABLE public.logs
SET SCHEMA "audit";

COMMIT;
