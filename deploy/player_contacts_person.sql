-- Deploy ff2b_db:player_contacts_person to pg
-- requires: schema_sport
-- requires: players

-- Les contacts (représentant légal, contact d'urgence) se rattachent à la
-- personne, plus seulement au profil joueur : un mineur bénévole ou
-- entraîneur a aussi un représentant légal, et un majeur qui ne joue pas peut
-- donner un contact d'urgence.
--
-- person_id est rempli pour les contacts existants, à partir de leur joueur.
-- player_id devient facultatif (il sera retiré plus tard) ; quand il est
-- rempli, la clé étrangère composée garantit qu'il désigne le joueur de la
-- même personne.

BEGIN;

ALTER TABLE sport.player_contacts
    ADD COLUMN person_id uuid
        REFERENCES directory.persons(ff2b_id) ON DELETE CASCADE;

UPDATE sport.player_contacts AS contact
SET person_id = player.person_id
FROM sport.players AS player
WHERE player.id = contact.player_id;

ALTER TABLE sport.player_contacts
    ALTER COLUMN person_id SET NOT NULL,
    ALTER COLUMN player_id DROP NOT NULL;

COMMENT ON COLUMN sport.player_contacts.person_id IS
    'Person the contact belongs to (legal representative or emergency contact).';
COMMENT ON COLUMN sport.player_contacts.player_id IS
    'Deprecated: player profile of the person, kept for older readers. Use person_id.';

ALTER TABLE sport.players
    ADD CONSTRAINT uq_players_id_person UNIQUE (id, person_id);

ALTER TABLE sport.player_contacts
    ADD CONSTRAINT player_contacts_player_person_fkey
        FOREIGN KEY (player_id, person_id)
        REFERENCES sport.players (id, person_id)
        ON DELETE CASCADE;

CREATE INDEX idx_player_contacts_person_id
    ON sport.player_contacts (person_id, contact_type);

COMMIT;
