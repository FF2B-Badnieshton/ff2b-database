-- Revert ff2b_db:create-schemas from pg

BEGIN;

DROP SCHEMA IF EXISTS shared;

DROP SCHEMA IF EXISTS iam;

DROP SCHEMA IF EXISTS "directory";

DROP SCHEMA IF  EXISTS governance;

DROP SCHEMA IF EXISTS facilities;

DROP SCHEMA IF EXISTS sport;

DROP SCHEMA IF EXISTS finance;

DROP SCHEMA IF EXISTS documents;

DROP SCHEMA IF EXISTS "audit";

COMMIT;
