-- Deploy ff2b_db:iam_refresh_tokens_family_created_at to pg
-- requires: iam_auth_tokens

-- Date de début de la session (de la famille de jetons) : l'API s'en sert
-- pour borner la durée d'une session. Sans elle, chaque rotation repartait
-- pour 30 jours, et une session utilisée une fois par mois ne mourait jamais.
--
-- Les jetons existants reçoivent la date de création du premier jeton de leur
-- famille : la purge supprime toujours une famille entière, jamais un jeton
-- seul, donc ce premier jeton est encore là.

BEGIN;

ALTER TABLE iam.refresh_tokens
    ADD COLUMN family_created_at timestamptz;

UPDATE iam.refresh_tokens t
SET family_created_at = f.first_created_at
FROM (
    SELECT family_id, min(created_at) AS first_created_at
    FROM iam.refresh_tokens
    GROUP BY family_id
) f
WHERE t.family_id = f.family_id;

ALTER TABLE iam.refresh_tokens
    ALTER COLUMN family_created_at SET DEFAULT now(),
    ALTER COLUMN family_created_at SET NOT NULL;

COMMENT ON COLUMN iam.refresh_tokens.family_created_at IS
    'Start of the login session (token family), copied to every token of the family. Bounds the lifetime of a session.';

COMMIT;
