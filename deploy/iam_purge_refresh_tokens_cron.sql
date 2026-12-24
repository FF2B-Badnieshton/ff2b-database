-- Deploy ff2b_db:iam_purge_refresh_tokens_cron to pg
-- requires: iam_purge_refresh_tokens
-- Planifie la purge quotidienne des jetons de rafraîchissement avec pg_cron.
--
-- Conditionnel : si pg_cron n'est pas disponible sur le serveur (ex. image
-- postgres officielle de la CI), le change ne fait rien et l'API devra
-- déclencher la purge elle-même (@nestjs/schedule).
--
-- Prérequis côté serveur quand pg_cron est disponible :
--   shared_preload_libraries = 'pg_cron'
--   cron.database_name       = '<nom de cette base>'
-- pg_cron ne s'installe que dans la base cron.database_name : sinon le
-- CREATE EXTENSION échoue, volontairement (mauvaise config à corriger).

BEGIN;

DO $do$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'pg_cron') THEN
        RAISE NOTICE 'pg_cron indisponible : purge des refresh tokens non planifiée';
        RETURN;
    END IF;

    CREATE EXTENSION IF NOT EXISTS pg_cron;

    -- cron.schedule avec un nom de job met à jour le job s'il existe déjà.
    PERFORM cron.schedule(
        'purge-refresh-tokens',
        '17 3 * * *',
        'SELECT iam.purge_refresh_tokens()'
    );
END
$do$;

COMMIT;
