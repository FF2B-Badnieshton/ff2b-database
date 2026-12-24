-- Verify ff2b_db:iam_auth_tokens on pg

BEGIN;

SELECT perms_version FROM iam.users WHERE false;

SELECT id, user_id, family_id, token_hash, expires_at, used_at, revoked_at, created_at
FROM iam.refresh_tokens
WHERE false;

ROLLBACK;
