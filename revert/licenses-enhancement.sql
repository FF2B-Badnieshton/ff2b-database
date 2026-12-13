-- Revert ff2b_db:licenses-enhancement from pg

BEGIN;

-- 2. Trigger anti-anonymisation
DROP TRIGGER licenses_person_not_anonymized ON finance.licenses;
DROP FUNCTION finance.forbid_license_for_anonymized_person();

-- 1. Unicite personne / saison / type
CREATE INDEX idx_licenses_person_season
    ON finance.licenses (person_id, season_id);

ALTER TABLE finance.licenses
    DROP CONSTRAINT licenses_person_season_type_key;

COMMIT;
