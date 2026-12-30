-- Revert ff2b_db:iam_custom_roles from pg
-- Échoue si deux rôles, archivés compris, ont le même nom : l'ancienne
-- contrainte ne l'accepte pas.

BEGIN;

DROP INDEX iam.uq_access_roles_label;

ALTER TABLE iam.access_roles
    DROP CONSTRAINT access_roles_system_not_archived_check,
    DROP COLUMN archived_at,
    DROP COLUMN is_system,
    ADD CONSTRAINT access_roles_label_key UNIQUE (label);

COMMIT;
