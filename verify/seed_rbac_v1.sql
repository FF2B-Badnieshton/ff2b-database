-- Verify ff2b_db:seed_rbac_v1 on pg

BEGIN;

SELECT 1 / (COUNT(*) = 4)::int
FROM iam.access_roles
WHERE code IN ('visitor', 'licensee', 'referent', 'functional_admin');

SELECT 1 / (COUNT(*) = 16)::int
FROM iam.role_permissions rp
JOIN iam.access_roles r ON r.id = rp.role_id
WHERE r.code IN ('visitor', 'licensee', 'referent', 'functional_admin');

ROLLBACK;
