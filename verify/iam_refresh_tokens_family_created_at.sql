-- Verify ff2b_db:iam_refresh_tokens_family_created_at on pg

BEGIN;

SELECT family_created_at FROM iam.refresh_tokens WHERE false;

SELECT 1/count(*) FROM information_schema.columns
WHERE table_schema = 'iam'
  AND table_name = 'refresh_tokens'
  AND column_name = 'family_created_at'
  AND is_nullable = 'NO';

ROLLBACK;
