-- Verify ff2b_db:player_contacts_person on pg

BEGIN;

SELECT person_id FROM sport.player_contacts WHERE false;

SELECT 1/count(*) FROM pg_constraint
WHERE conrelid = 'sport.player_contacts'::regclass
  AND conname = 'player_contacts_player_person_fkey';

ROLLBACK;
