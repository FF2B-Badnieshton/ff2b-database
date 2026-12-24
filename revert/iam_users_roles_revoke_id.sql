-- Revert ff2b_db:iam_users_roles_revoke_id from pg

BEGIN;

ALTER TABLE iam.users_roles DROP COLUMN revoked_by;

COMMIT;
