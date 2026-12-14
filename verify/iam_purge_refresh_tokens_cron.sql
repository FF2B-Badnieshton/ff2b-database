-- Verify ff2b_db:iam_purge_refresh_tokens_cron on pg

BEGIN;

DO $do$
BEGIN
    -- Sans pg_cron disponible, le deploy ne fait rien : rien à vérifier.
    IF NOT EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'pg_cron') THEN
        RETURN;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron') THEN
        RAISE EXCEPTION 'Extension manquante : pg_cron';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM cron.job
        WHERE jobname = 'purge-refresh-tokens'
          AND schedule = '17 3 * * *'
          AND database = current_database()
    ) THEN
        RAISE EXCEPTION 'Job pg_cron manquant : purge-refresh-tokens';
    END IF;
END
$do$;

ROLLBACK;
