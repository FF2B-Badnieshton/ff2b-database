-- Revert ff2b_db:iam_email_change_links from pg

BEGIN;

-- L'ancienne contrainte refuse ces liens, qui ne serviraient plus à rien.
DELETE FROM iam.password_reset_tokens WHERE purpose = 'email_change';

ALTER TABLE iam.password_reset_tokens
    DROP CONSTRAINT password_reset_tokens_new_email_check,
    DROP COLUMN new_email,
    DROP CONSTRAINT password_reset_tokens_purpose_check,
    ADD CONSTRAINT password_reset_tokens_purpose_check
        CHECK (purpose IN ('reset', 'invitation'));

COMMENT ON COLUMN iam.password_reset_tokens.purpose IS
    'reset: forgotten password link; invitation: link to choose the first password of an invited account.';

COMMIT;
