-- Deploy ff2b_db:iam_anonymization_users to pg

BEGIN;

ALTER TABLE iam.users
  ADD COLUMN anonymized_at timestamptz,
  ALTER COLUMN email     DROP NOT NULL,
  ALTER COLUMN password  DROP NOT NULL,
  ALTER COLUMN person_id DROP NOT NULL;

-- Soit le compte est complet, soit il est entièrement anonymisé.
ALTER TABLE iam.users ADD CONSTRAINT users_anonymized_check CHECK (
  (anonymized_at IS NULL     AND email IS NOT NULL AND password IS NOT NULL AND person_id IS NOT NULL)
  OR
  (anonymized_at IS NOT NULL AND email IS NULL     AND password IS NULL     AND person_id IS NULL)
);

-- Un compte ne se supprime jamais.
CREATE FUNCTION iam.users_forbid_delete() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'Un compte ne peut pas être supprimé, seulement anonymisé.'
    USING ERRCODE = 'restrict_violation', CONSTRAINT = 'users_no_delete';
END $$;

CREATE TRIGGER users_no_delete
  BEFORE DELETE ON iam.users
  FOR EACH ROW EXECUTE FUNCTION iam.users_forbid_delete();

-- Une anonymisation est définitive.
CREATE FUNCTION iam.users_forbid_update_anonymized() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'Un compte anonymisé ne peut plus être modifié.'
    USING ERRCODE = 'restrict_violation', CONSTRAINT = 'users_anonymized_frozen';
END $$;

CREATE TRIGGER users_anonymized_frozen
  BEFORE UPDATE ON iam.users
  FOR EACH ROW WHEN (OLD.anonymized_at IS NOT NULL)
  EXECUTE FUNCTION iam.users_forbid_update_anonymized();

-- Les rôles d'un compte ne doivent plus disparaître en cascade.
ALTER TABLE iam.users_roles
  DROP CONSTRAINT users_roles_user_id_fkey,
  ADD  CONSTRAINT users_roles_user_id_fkey
       FOREIGN KEY (user_id) REFERENCES iam.users(id) ON DELETE RESTRICT;

COMMIT;