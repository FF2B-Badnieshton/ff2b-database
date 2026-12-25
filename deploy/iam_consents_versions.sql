-- Deploy ff2b_db:iam_consents_versions to pg
-- requires: schema_iam
-- requires: persons_identity_check

-- Consentements : un historique qu'on ne réécrit jamais.
--
-- 1. Chaque type de consentement a une version en cours (celle du document à
--    accepter, par exemple « 2026-12 »), et chaque consentement garde la
--    version qu'il accepte ou refuse. Les consentements d'avant n'ont pas de
--    version connue : la colonne reste nullable pour eux, mais une nouvelle
--    ligne en exige une (CHECK NOT VALID).
-- 2. Un consentement ne se modifie ni ne se supprime : un nouveau choix est
--    une nouvelle ligne, et le choix en cours est la ligne la plus récente.
-- 3. Une personne anonymisée (status = 2) ne reçoit plus de consentement.

BEGIN;

ALTER TABLE iam.consents_type
    ADD COLUMN current_version text NOT NULL DEFAULT '1';
ALTER TABLE iam.consents_type
    ALTER COLUMN current_version DROP DEFAULT;

COMMENT ON COLUMN iam.consents_type.current_version IS
    'Version of the document a new consent accepts or refuses.';

ALTER TABLE iam.consents
    ADD COLUMN version text,
    ADD CONSTRAINT consents_version_required CHECK (version IS NOT NULL) NOT VALID;

COMMENT ON COLUMN iam.consents.version IS
    'Version of the document accepted or refused (NULL only for consents given before this column).';

-- Le choix en cours d'une personne, pour un type : la ligne la plus récente.
CREATE INDEX idx_consents_person_type_latest
    ON iam.consents (person_id, consent_type_id, given_at DESC, id DESC);

CREATE FUNCTION iam.consents_forbid_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'Un consentement ne se modifie ni ne se supprime : un nouveau choix est une nouvelle ligne.'
        USING ERRCODE = 'restrict_violation',
              CONSTRAINT = 'consents_append_only';
END;
$$;

CREATE TRIGGER consents_append_only
    BEFORE UPDATE OR DELETE ON iam.consents
    FOR EACH ROW
    EXECUTE FUNCTION iam.consents_forbid_change();

CREATE TRIGGER consents_no_truncate
    BEFORE TRUNCATE ON iam.consents
    FOR EACH STATEMENT
    EXECUTE FUNCTION iam.consents_forbid_change();

CREATE FUNCTION iam.forbid_consent_for_anonymized_person()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM directory.persons
        WHERE ff2b_id = NEW.person_id AND status = 2
        FOR SHARE
    ) THEN
        RAISE EXCEPTION 'La personne % est anonymisée : elle ne peut plus donner de consentement.',
            NEW.person_id
            USING ERRCODE = 'foreign_key_violation',
                  CONSTRAINT = 'consents_person_not_anonymized';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER consents_person_not_anonymized
    BEFORE INSERT ON iam.consents
    FOR EACH ROW
    EXECUTE FUNCTION iam.forbid_consent_for_anonymized_person();

COMMIT;
