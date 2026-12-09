-- Revert ff2b_db:persons_unique_email from pg

BEGIN;

DROP INDEX IF EXISTS directory.idx_persons_phone_number;
DROP INDEX IF EXISTS directory.uq_persons_email;

-- Les valeurs NULL redeviennent des chaînes vides pour pouvoir rétablir NOT NULL
UPDATE directory.persons SET email = '' WHERE email IS NULL;
UPDATE directory.persons SET phone_number = '' WHERE phone_number IS NULL;

ALTER TABLE directory.persons
    ALTER COLUMN email SET NOT NULL,
    ALTER COLUMN phone_number SET NOT NULL;
    ALTER COLUMN birthdate SET NOT NULL;
    ALTER COLUMN last_name SET NOT NULL;
    ALTER COLUMN first_name SET NOT NULL;

COMMIT;
