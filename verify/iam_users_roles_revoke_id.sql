-- Verify ff2b_db:iam_users_roles_revoke_id on pg

BEGIN;

SELECT revoked_by FROM iam.users_roles WHERE false;

ROLLBACK;
