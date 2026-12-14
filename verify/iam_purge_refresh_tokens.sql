-- Verify ff2b_db:iam_purge_refresh_tokens on pg

BEGIN;

SELECT has_function_privilege('iam.purge_refresh_tokens(interval)', 'execute');

-- Exécution réelle (annulée par le ROLLBACK) : la requête doit être valide.
SELECT iam.purge_refresh_tokens(interval '100 years');

ROLLBACK;
