-- Deploy ff2b_db:iam_users_roles_revoke_id to pg

BEGIN;

ALTER TABLE iam.users_roles
  ADD COLUMN revoked_by uuid,
  ADD CONSTRAINT users_roles_revoked_by_fkey
    FOREIGN KEY (revoked_by) REFERENCES iam.users (id) ON DELETE SET NULL,
  -- On ne peut pas désigner l'auteur d'un retrait qui n'a pas eu lieu.
  ADD CONSTRAINT users_roles_revoked_by_check
    CHECK (revoked_by IS NULL OR revoked_at IS NOT NULL);

COMMENT ON COLUMN iam.users_roles.revoked_by IS
  'Compte qui a retiré le rôle. NULL pour un rôle actif, ou pour un retrait antérieur à cette colonne.';

COMMIT;
