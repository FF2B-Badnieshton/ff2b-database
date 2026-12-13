-- Verify ff2b_db:licenses-enhancement on pg

-- 1. Unicite personne / saison / type
SELECT 1 / COUNT(*)
FROM pg_constraint
WHERE conname = 'licenses_person_season_type_key'
  AND conrelid = 'finance.licenses'::regclass;

-- 2. Trigger anti-anonymisation
SELECT 1 / COUNT(*)
FROM pg_trigger
WHERE tgname = 'licenses_person_not_anonymized'
  AND tgrelid = 'finance.licenses'::regclass;
