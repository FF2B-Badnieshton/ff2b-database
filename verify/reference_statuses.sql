-- Verify ff2b_db:reference_statuses on pg

BEGIN;

SELECT 1/count(*) FROM directory.person_status WHERE id = 2 AND code = 'deleted';
SELECT 1/count(*) FROM iam.users_status WHERE id = 2 AND code = 'deleted';

SELECT 1/count(*) FROM pg_trigger
WHERE tgname IN ('person_status_reserved', 'users_status_reserved')
HAVING count(*) = 2;

ROLLBACK;
