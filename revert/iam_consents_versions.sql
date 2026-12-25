-- Revert ff2b_db:iam_consents_versions from pg

BEGIN;

DROP TRIGGER consents_person_not_anonymized ON iam.consents;
DROP FUNCTION iam.forbid_consent_for_anonymized_person();
DROP TRIGGER consents_no_truncate ON iam.consents;
DROP TRIGGER consents_append_only ON iam.consents;
DROP FUNCTION iam.consents_forbid_change();
DROP INDEX iam.idx_consents_person_type_latest;
ALTER TABLE iam.consents
    DROP CONSTRAINT consents_version_required,
    DROP COLUMN version;
ALTER TABLE iam.consents_type DROP COLUMN current_version;

COMMIT;
