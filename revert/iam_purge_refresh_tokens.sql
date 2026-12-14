-- Revert ff2b_db:iam_purge_refresh_tokens from pg

BEGIN;

DROP FUNCTION iam.purge_refresh_tokens(interval);

COMMIT;
