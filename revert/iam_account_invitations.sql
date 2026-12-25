-- Revert ff2b_db:iam_account_invitations from pg

BEGIN;

ALTER TABLE iam.password_reset_tokens DROP COLUMN purpose;

ALTER TABLE iam.users DROP CONSTRAINT users_invited_check;
ALTER TABLE iam.users DROP CONSTRAINT users_anonymized_check;
ALTER TABLE iam.users ADD CONSTRAINT users_anonymized_check CHECK (
  (anonymized_at IS NULL     AND email IS NOT NULL AND password IS NOT NULL AND person_id IS NOT NULL)
  OR
  (anonymized_at IS NOT NULL AND email IS NULL     AND password IS NULL     AND person_id IS NULL)
);

CREATE OR REPLACE FUNCTION shared.forbid_reserved_status_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.code IN ('active', 'deleted')
       AND (TG_OP = 'DELETE' OR NEW.id <> OLD.id OR NEW.code <> OLD.code) THEN
        RAISE EXCEPTION 'Le statut « % » de %.% est réservé : il ne peut être ni supprimé, ni changer d''id ou de code.',
            OLD.code, TG_TABLE_SCHEMA, TG_TABLE_NAME
            USING ERRCODE = 'restrict_violation',
                  CONSTRAINT = TG_TABLE_NAME || '_reserved';
    END IF;
    RETURN CASE TG_OP WHEN 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

DELETE FROM iam.users_status WHERE id = 3 AND code = 'invited';

COMMIT;
