-- Deploy ff2b_db:iam_password_reset_tokens to pg
-- requires: iam_auth_tokens

-- Jetons de réinitialisation du mot de passe (« mot de passe oublié »).
-- L'API envoie le jeton par mail ; seul son SHA-256 est gardé ici. Un jeton
-- sert une seule fois (used_at) et expire vite (30 minutes, réglé par l'API).

BEGIN;

CREATE TABLE iam.password_reset_tokens (
    id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     uuid        NOT NULL REFERENCES iam.users(id) ON DELETE CASCADE,
    token_hash  bytea       NOT NULL,
    expires_at  timestamptz NOT NULL,
    used_at     timestamptz,
    created_at  timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT password_reset_tokens_token_hash_key UNIQUE (token_hash),
    CONSTRAINT password_reset_tokens_expiry_check CHECK (expires_at > created_at)
);

COMMENT ON TABLE iam.password_reset_tokens IS
    'Hashed single-use password reset tokens, sent by mail.';

-- Les demandes d'un compte : la limite de demandes par heure et le ménage
-- des anciens jetons passent par là.
CREATE INDEX idx_password_reset_tokens_user_id
    ON iam.password_reset_tokens (user_id, created_at);

COMMIT;
