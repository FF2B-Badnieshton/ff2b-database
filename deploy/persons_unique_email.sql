-- Deploy ff2b_db:persons_unique_email to pg
-- requires: schema_directory

-- Un mineur sans adresse mail ni téléphone personnel est désormais joignable
-- via sport.player_contacts : persons.email / persons.phone_number deviennent
-- facultatifs, et l'email devient unique (insensible à la casse et aux espaces).

BEGIN;

-- 1. Colonnes facultatives
ALTER TABLE directory.persons
    ALTER COLUMN email DROP NOT NULL,
    ALTER COLUMN phone_number DROP NOT NULL,
    ALTER COLUMN birthdate DROP NOT NULL,
    ALTER COLUMN last_name DROP NOT NULL,
    ALTER COLUMN first_name DROP NOT NULL;

-- 4. Unicité de l'email, insensible à la casse et aux espaces
CREATE UNIQUE INDEX uq_persons_email
    ON directory.persons (LOWER(TRIM(email)))
    WHERE email IS NOT NULL;

-- 5. Index de recherche sur le téléphone (non unique : numéros partagés possibles)
CREATE INDEX idx_persons_phone_number
    ON directory.persons (phone_number)
    WHERE phone_number IS NOT NULL;

COMMIT;
