-- Verify ff2b_db:users_person_not_anonymized on pg

BEGIN;

SELECT 1/count(*) FROM pg_trigger
WHERE tgrelid = 'iam.users'::regclass
  AND tgname = 'users_person_not_anonymized';

ROLLBACK;
