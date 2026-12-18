-- Verify ff2b_db:iam_anonymization_users on pg

BEGIN;

SELECT anonymized_at FROM iam.users WHERE false;
SELECT 1/count(*) FROM pg_constraint WHERE conname = 'users_anonymized_check';
SELECT 1/count(*) FROM pg_trigger WHERE tgname IN ('users_no_delete', 'users_anonymized_frozen') HAVING count(*) = 2;

ROLLBACK;
