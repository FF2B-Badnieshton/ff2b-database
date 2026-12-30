-- Deploy ff2b_db:iam_custom_roles to pg
-- requires: seed_rbac_v1

-- Rôles personnalisés, créés depuis l'interface de gestion.
--
-- 1. is_system distingue les rôles de base, définis par le seed de l'API et
--    verrouillés, des rôles personnalisés.
-- 2. Un rôle qui a été donné reste cité par iam.users_roles : il ne se supprime
--    pas, il s'archive (archived_at).
-- 3. Le nom est unique parmi les rôles non archivés, sans tenir compte de la
--    casse : un rôle archivé libère le sien.

BEGIN;

ALTER TABLE iam.access_roles
    ADD COLUMN is_system   boolean NOT NULL DEFAULT false,
    ADD COLUMN archived_at timestamptz,
    ADD CONSTRAINT access_roles_system_not_archived_check
        CHECK (NOT (is_system AND archived_at IS NOT NULL)),
    DROP CONSTRAINT access_roles_label_key;

UPDATE iam.access_roles
SET is_system = true
WHERE code IN ('visitor', 'licensee', 'referent', 'functional_admin');

CREATE UNIQUE INDEX uq_access_roles_label
    ON iam.access_roles (lower(label))
    WHERE archived_at IS NULL;

COMMENT ON COLUMN iam.access_roles.is_system IS
    'Base role, defined by the API seed and locked. False: custom role.';
COMMENT ON COLUMN iam.access_roles.archived_at IS
    'Archiving timestamp of a custom role, which can no longer be granted (rows are never deleted).';

COMMIT;
