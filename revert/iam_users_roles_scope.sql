-- Revert ff2b_db:iam_users_roles_scope from pg
-- Attention : ne garde qu'une ligne par (role_id, user_id).

BEGIN;

DELETE FROM iam.users_roles a
USING iam.users_roles b
WHERE a.role_id = b.role_id
  AND a.user_id = b.user_id
  AND a.id < b.id;

ALTER TABLE iam.users_roles
    DROP COLUMN granted_by,
    DROP COLUMN revoked_at,
    DROP COLUMN ends_at,
    DROP COLUMN starts_at,
    DROP COLUMN site_id,
    DROP COLUMN id;

ALTER TABLE iam.users_roles ADD PRIMARY KEY (role_id, user_id);

COMMIT;
