-- Verify ff2b_db:iam_password_reset_tokens on pg

BEGIN;

SELECT id, user_id, token_hash, expires_at, used_at, created_at
FROM iam.password_reset_tokens
WHERE false;

ROLLBACK;
