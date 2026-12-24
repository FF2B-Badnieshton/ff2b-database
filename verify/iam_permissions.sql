-- Verify ff2b_db:iam_permissions on pg

BEGIN;

SELECT id, code, label FROM iam.permissions WHERE false;
SELECT role_id, permission_id FROM iam.role_permissions WHERE false;

ROLLBACK;
