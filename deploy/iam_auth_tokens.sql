-- Deploy ff2b_db:iam_auth_tokens to pg
-- requires: schema_iam

BEGIN;

-- Incremente a chaque changement de droits : un JWT portant une ancienne
-- version est refuse a la requete suivante.
ALTER TABLE iam.users ADD COLUMN perms_version integer NOT NULL DEFAULT 1;

COMMENT ON COLUMN iam.users.perms_version IS 'Rights version, bumped on every role grant or revocation to invalidate issued JWTs.';

CREATE TABLE iam.refresh_tokens (
    id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     uuid        NOT NULL REFERENCES iam.users(id) ON DELETE CASCADE,
    family_id   uuid        NOT NULL,          -- une famille = une connexion
    token_hash  bytea       NOT NULL UNIQUE,   -- SHA-256, jamais le jeton en clair
    expires_at  timestamptz NOT NULL,
    used_at     timestamptz,                   -- rotation : jeton deja echange
    revoked_at  timestamptz,
    created_at  timestamptz NOT NULL DEFAULT now()
);

COMMENT ON TABLE iam.refresh_tokens IS 'Hashed refresh tokens, rotated on each use and grouped by login family.';

CREATE INDEX idx_refresh_tokens_user_id   ON iam.refresh_tokens (user_id);
CREATE INDEX idx_refresh_tokens_family_id ON iam.refresh_tokens (family_id);

COMMIT;
