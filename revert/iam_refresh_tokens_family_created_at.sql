-- Revert ff2b_db:iam_refresh_tokens_family_created_at from pg

BEGIN;

ALTER TABLE iam.refresh_tokens DROP COLUMN family_created_at;

COMMIT;
