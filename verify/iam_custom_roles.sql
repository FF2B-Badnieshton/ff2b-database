-- Verify ff2b_db:iam_custom_roles on pg

BEGIN;

SELECT is_system, archived_at FROM iam.access_roles WHERE false;

-- Les quatre rôles de base sont verrouillés.
SELECT 1/(CASE WHEN count(*) = 4 THEN 1 ELSE 0 END)
FROM iam.access_roles
WHERE is_system
  AND code IN ('visitor', 'licensee', 'referent', 'functional_admin');

SELECT 1/count(*) FROM pg_indexes
WHERE schemaname = 'iam' AND indexname = 'uq_access_roles_label';

ROLLBACK;
