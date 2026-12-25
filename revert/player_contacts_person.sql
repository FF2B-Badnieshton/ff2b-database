-- Revert ff2b_db:player_contacts_person from pg
-- Échoue s'il existe un contact sans joueur : il faudrait d'abord le
-- rattacher à un profil joueur, ou le supprimer.

BEGIN;

DROP INDEX sport.idx_player_contacts_person_id;
ALTER TABLE sport.player_contacts
    DROP CONSTRAINT player_contacts_player_person_fkey;
ALTER TABLE sport.players DROP CONSTRAINT uq_players_id_person;
ALTER TABLE sport.player_contacts
    ALTER COLUMN player_id SET NOT NULL,
    DROP COLUMN person_id;

COMMIT;
