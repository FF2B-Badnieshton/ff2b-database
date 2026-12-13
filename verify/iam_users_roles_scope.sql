-- Verify ff2b_db:iam_users_roles_scope on pg

BEGIN;

SELECT id, user_id, role_id, site_id, starts_at, ends_at, revoked_at, granted_by
FROM iam.users_roles
WHERE false;

ROLLBACK;
