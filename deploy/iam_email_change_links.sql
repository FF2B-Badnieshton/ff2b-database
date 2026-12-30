-- Deploy ff2b_db:iam_email_change_links to pg
-- requires: iam_account_invitations

-- Changement de l'e-mail de connexion par le titulaire du compte : l'API envoie
-- un lien à la nouvelle adresse, et l'e-mail ne change qu'au clic.
--
-- Le lien est un jeton de iam.password_reset_tokens, avec son propre motif.
-- new_email garde l'adresse demandée le temps que le lien serve : c'est une
-- donnée personnelle, que l'API vide dès que le lien a servi ou est annulé.

BEGIN;

ALTER TABLE iam.password_reset_tokens
    ADD COLUMN new_email text,
    DROP CONSTRAINT password_reset_tokens_purpose_check,
    ADD CONSTRAINT password_reset_tokens_purpose_check
        CHECK (purpose IN ('reset', 'invitation', 'email_change')),
    ADD CONSTRAINT password_reset_tokens_new_email_check CHECK (
        CASE WHEN purpose = 'email_change'
             THEN used_at IS NOT NULL OR new_email IS NOT NULL
             ELSE new_email IS NULL
        END
    );

COMMENT ON COLUMN iam.password_reset_tokens.purpose IS
    'reset: forgotten password link; invitation: link to choose the first password of an invited account; email_change: link that confirms a new login email.';
COMMENT ON COLUMN iam.password_reset_tokens.new_email IS
    'Requested login email (email_change only). Personal data: cleared once the link is used or cancelled.';

COMMIT;
