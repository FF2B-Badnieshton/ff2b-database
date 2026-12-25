-- Verify ff2b_db:iam_consents_versions on pg

BEGIN;

SELECT current_version FROM iam.consents_type WHERE false;
SELECT version FROM iam.consents WHERE false;

SELECT 1/count(*) FROM pg_trigger
WHERE tgrelid = 'iam.consents'::regclass
  AND tgname IN ('consents_append_only', 'consents_no_truncate', 'consents_person_not_anonymized')
HAVING count(*) = 3;

ROLLBACK;
