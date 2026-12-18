-- Revert ff2b_db:users_roles_no_overlap from pg

BEGIN;

ALTER TABLE iam.users_roles DROP CONSTRAINT users_roles_no_overlap;

-- btree_gist est laissée en place : d'autres changes pourraient s'en servir.

COMMIT;
