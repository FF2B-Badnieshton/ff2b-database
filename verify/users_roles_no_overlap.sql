-- Verify ff2b_db:users_roles_no_overlap on pg

BEGIN;

SELECT 1 / COUNT(*)
FROM pg_constraint
WHERE conrelid = 'iam.users_roles'::regclass
  AND conname = 'users_roles_no_overlap'
  AND contype = 'x';

ROLLBACK;
