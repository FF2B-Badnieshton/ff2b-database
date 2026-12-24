-- Revert ff2b_db:iam_auth_tokens from pg

BEGIN;

DROP TABLE iam.refresh_tokens;
ALTER TABLE iam.users DROP COLUMN perms_version;

COMMIT;
