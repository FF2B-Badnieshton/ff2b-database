-- Deploy ff2b_db:iam_account_invitations to pg
-- requires: reference_statuses
-- requires: iam_anonymization_users
-- requires: iam_password_reset_tokens

-- Comptes invités : la FF2B crée le compte avec l'e-mail de la personne, et
-- un mail l'invite à choisir son mot de passe.
--
-- 1. Un statut de compte « invited », d'id 3, réservé comme « active » et
--    « deleted » : l'API et la contrainte users_invited_check comptent dessus.
-- 2. Un compte invité, et lui seul, n'a pas encore de mot de passe.
-- 3. Les jetons de iam.password_reset_tokens servent aussi aux invitations :
--    la colonne purpose les distingue, pour qu'un lien d'invitation ne serve
--    pas à réinitialiser un mot de passe, et l'inverse.

BEGIN;

INSERT INTO iam.users_status (id, code, label)
OVERRIDING SYSTEM VALUE
VALUES (3, 'invited', 'Invité')
ON CONFLICT DO NOTHING;

SELECT setval(
    pg_get_serial_sequence('iam.users_status', 'id'),
    (SELECT max(id) FROM iam.users_status)
);

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM iam.users_status WHERE id = 3 AND code = 'invited'
    ) THEN
        RAISE EXCEPTION 'iam.users_status : le statut « invited » doit avoir l''id 3.';
    END IF;
END $$;

CREATE OR REPLACE FUNCTION shared.forbid_reserved_status_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.code IN ('active', 'deleted', 'invited')
       AND (TG_OP = 'DELETE' OR NEW.id <> OLD.id OR NEW.code <> OLD.code) THEN
        RAISE EXCEPTION 'Le statut « % » de %.% est réservé : il ne peut être ni supprimé, ni changer d''id ou de code.',
            OLD.code, TG_TABLE_SCHEMA, TG_TABLE_NAME
            USING ERRCODE = 'restrict_violation',
                  CONSTRAINT = TG_TABLE_NAME || '_reserved';
    END IF;
    RETURN CASE TG_OP WHEN 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

ALTER TABLE iam.users DROP CONSTRAINT users_anonymized_check;
ALTER TABLE iam.users ADD CONSTRAINT users_anonymized_check CHECK (
  (anonymized_at IS NULL     AND email IS NOT NULL AND person_id IS NOT NULL)
  OR
  (anonymized_at IS NOT NULL AND email IS NULL     AND password IS NULL     AND person_id IS NULL)
);

ALTER TABLE iam.users ADD CONSTRAINT users_invited_check CHECK (
  anonymized_at IS NOT NULL
  OR (statut IS NOT DISTINCT FROM 3) = (password IS NULL)
);

ALTER TABLE iam.password_reset_tokens
    ADD COLUMN purpose text NOT NULL DEFAULT 'reset'
        CONSTRAINT password_reset_tokens_purpose_check
            CHECK (purpose IN ('reset', 'invitation'));

COMMENT ON COLUMN iam.password_reset_tokens.purpose IS
    'reset: forgotten password link; invitation: link to choose the first password of an invited account.';

COMMIT;
