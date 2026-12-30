-- Verify ff2b_db:iam_email_change_links on pg

BEGIN;

SELECT new_email FROM iam.password_reset_tokens WHERE false;

SELECT 1/count(*) FROM pg_constraint
WHERE conrelid = 'iam.password_reset_tokens'::regclass
  AND conname = 'password_reset_tokens_new_email_check';

SELECT 1/count(*) FROM pg_constraint
WHERE conrelid = 'iam.password_reset_tokens'::regclass
  AND conname = 'password_reset_tokens_purpose_check'
  AND pg_get_constraintdef(oid) LIKE '%email_change%';

ROLLBACK;
