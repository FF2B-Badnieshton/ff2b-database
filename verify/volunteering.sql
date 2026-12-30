-- Verify ff2b_db:volunteering on pg

BEGIN;

SELECT person_id, site_id, skills, availability, note, is_active, created_at
FROM volunteering.volunteers WHERE false;
SELECT id, title, description, site_id, place, starts_at, ends_at, capacity, manager_id, status, created_at
FROM volunteering.missions WHERE false;
SELECT id, mission_id, person_id, status, requested_at, decided_at, decided_by
FROM volunteering.assignments WHERE false;

SELECT 1/(CASE WHEN count(*) = 2 THEN 1 ELSE 0 END) FROM pg_trigger
WHERE tgname IN ('volunteers_person_not_anonymized', 'assignments_person_not_anonymized');

SELECT 1/(CASE WHEN to_regclass('public.volunteers') IS NULL THEN 1 ELSE 0 END);

-- Chaque personne inscrite comme bénévole a un profil.
SELECT 1/(CASE WHEN count(*) = 0 THEN 1 ELSE 0 END)
FROM directory.person_roles pr
JOIN directory.roles r ON r.id = pr.role_id AND r.code = 'benevole'
JOIN directory.persons p ON p.ff2b_id = pr.person_id
WHERE p.status IS DISTINCT FROM 2
  AND NOT EXISTS (SELECT 1 FROM volunteering.volunteers v WHERE v.person_id = pr.person_id);

ROLLBACK;
