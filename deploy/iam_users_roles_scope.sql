-- Deploy ff2b_db:iam_users_roles_scope to pg
-- requires: schema_iam
-- requires: schema_facilities
-- Une ligne = un role donne a un compte, sur une portee, pour une periode.
-- Un role est actif si revoked_at IS NULL et starts_at <= now() < ends_at.

BEGIN;

-- Un compte peut avoir plusieurs fois le meme role (ex. referent de deux
-- sites, ou mandats successifs) : la cle (role_id, user_id) ne suffit plus.
ALTER TABLE iam.users_roles DROP CONSTRAINT users_roles_pkey;

ALTER TABLE iam.users_roles
    ADD COLUMN id         uuid        NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    ADD COLUMN site_id    integer     REFERENCES facilities.practice_sites(id) ON DELETE RESTRICT,
    ADD COLUMN starts_at  timestamptz NOT NULL DEFAULT now(),
    ADD COLUMN ends_at    timestamptz,                -- NULL = sans fin
    ADD COLUMN revoked_at timestamptz,                -- on revoque, on ne supprime pas
    ADD COLUMN granted_by uuid        REFERENCES iam.users(id) ON DELETE SET NULL,
    ADD CONSTRAINT users_roles_dates_check CHECK (ends_at IS NULL OR ends_at > starts_at);

COMMENT ON COLUMN iam.users_roles.id IS 'Unique identifier for this role assignment.';
COMMENT ON COLUMN iam.users_roles.site_id IS 'Scope of the role: NULL = whole federation, otherwise this practice site only.';
COMMENT ON COLUMN iam.users_roles.starts_at IS 'Start of validity of the role.';
COMMENT ON COLUMN iam.users_roles.ends_at IS 'End of validity of the role (NULL = no end).';
COMMENT ON COLUMN iam.users_roles.revoked_at IS 'Revocation timestamp (rows are never deleted).';
COMMENT ON COLUMN iam.users_roles.granted_by IS 'Account that granted the role.';

CREATE INDEX idx_users_roles_site_id ON iam.users_roles (site_id) WHERE site_id IS NOT NULL;

COMMIT;
