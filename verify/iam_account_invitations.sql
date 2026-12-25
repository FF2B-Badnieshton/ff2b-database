-- Verify ff2b_db:iam_account_invitations on pg

BEGIN;

SELECT 1/count(*) FROM iam.users_status WHERE id = 3 AND code = 'invited';

SELECT 1/count(*) FROM pg_constraint
WHERE conrelid = 'iam.users'::regclass
  AND conname = 'users_invited_check';

SELECT purpose FROM iam.password_reset_tokens WHERE false;

ROLLBACK;
