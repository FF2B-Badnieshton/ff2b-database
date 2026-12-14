-- Revert ff2b_db:iam_purge_refresh_tokens_cron from pg

BEGIN;

DO $do$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron') THEN
        RETURN;
    END IF;

    IF EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'purge-refresh-tokens') THEN
        PERFORM cron.unschedule('purge-refresh-tokens');
    END IF;
END
$do$;

-- L'extension est conservée : d'autres jobs peuvent en dépendre.

COMMIT;
