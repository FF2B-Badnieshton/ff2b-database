-- Deploy ff2b_db:persons_identity_check to pg
-- requires: persons_unique_email

-- Prénom, nom et date de naissance sont obligatoires pour toute personne,
-- sauf celles au statut 2 (pour qui ces champs restent facultatifs).

BEGIN;

ALTER TABLE directory.persons
  ADD CONSTRAINT chk_persons_identity CHECK (
    status IS NOT DISTINCT FROM 2
    OR (first_name IS NOT NULL AND last_name IS NOT NULL AND birthdate IS NOT NULL)
  );

COMMIT;
