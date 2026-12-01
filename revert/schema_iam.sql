-- Revert ff2b_db:schema_iam from pg

BEGIN;

ALTER TABLE IF EXISTS iam.users SET SCHEMA public;
ALTER TABLE IF EXISTS iam.access_roles SET SCHEMA public;
ALTER TABLE IF EXISTS iam.users_roles SET SCHEMA public;
ALTER TABLE IF EXISTS iam.consents SET SCHEMA public;
ALTER TABLE IF EXISTS iam.consents_type SET SCHEMA public;
ALTER TABLE IF EXISTS iam.users_status SET SCHEMA public;

ALTER TABLE IF EXISTS iam.consents_type
SET SCHEMA "public";

COMMIT;
