-- Revert ff2b_db:iam_password_reset_tokens from pg

BEGIN;

DROP TABLE iam.password_reset_tokens;

COMMIT;
