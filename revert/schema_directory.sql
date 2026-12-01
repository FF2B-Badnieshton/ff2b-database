-- Revert ff2b_db:schema_directory from pg

BEGIN;

ALTER TABLE IF EXISTS directory.persons SET SCHEMA public;
ALTER TABLE IF EXISTS directory.person_roles SET SCHEMA public;
ALTER TABLE IF EXISTS directory.roles SET SCHEMA public;
ALTER TABLE IF EXISTS directory.person_status SET SCHEMA public;
ALTER TABLE IF EXISTS directory.organizations SET SCHEMA public;
ALTER TABLE IF EXISTS directory.organization_types SET SCHEMA public;
ALTER TABLE IF EXISTS directory.organizations_contact SET SCHEMA public;
ALTER TABLE IF EXISTS directory.contacts SET SCHEMA public;

COMMIT;
