-- Deploy ff2b_db:iam_purge_refresh_tokens to pg
-- requires: iam_auth_tokens

BEGIN;

/*
 * Supprime les familles de jetons de rafraîchissement mortes : celles dont
 * plus aucun jeton ne peut être échangé, depuis plus de `retention`.
 * Une famille est morte quand son dernier jeton a expiré, ou quand elle a été
 * révoquée (logout, réutilisation détectée). On supprime la famille entière,
 * jamais un jeton seul : sinon on perdrait la détection de réutilisation.
 * Renvoie le nombre de jetons supprimés.
 */
CREATE FUNCTION iam.purge_refresh_tokens(retention interval DEFAULT interval '7 days')
RETURNS integer
LANGUAGE sql
AS $$
  WITH dead_families AS (
    SELECT family_id
    FROM iam.refresh_tokens
    GROUP BY family_id
    HAVING max(expires_at) < now() - retention
        OR (bool_and(revoked_at IS NOT NULL) AND max(revoked_at) < now() - retention)
  ),
  deleted AS (
    DELETE FROM iam.refresh_tokens t
    USING dead_families d
    WHERE t.family_id = d.family_id
    RETURNING 1
  )
  SELECT count(*)::int FROM deleted;
$$;

COMMENT ON FUNCTION iam.purge_refresh_tokens(interval) IS
    'Deletes whole refresh token families that are expired or revoked for more than `retention`. Returns the number of deleted tokens.';

COMMIT;
