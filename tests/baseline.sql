-- Tests métier du schéma. Tout est annulé à la fin : rien ne reste en base.
--
--   psql -X -v ON_ERROR_STOP=1 -d <base> -f tests/baseline.sql
--
-- À lancer sur une base déployée, avec le propriétaire du schéma. Le premier
-- test qui échoue arrête le script.

\set QUIET on
BEGIN;

-- Exécute `p_sql`, qui doit être refusé par la contrainte ou le trigger
-- `p_constraint`. Les triggers différés sont vérifiés tout de suite.
CREATE FUNCTION pg_temp.refused(p_label text, p_sql text, p_constraint text)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE
    v_constraint text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        SET CONSTRAINTS ALL IMMEDIATE;
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint IS DISTINCT FROM p_constraint THEN
            RAISE EXCEPTION 'ÉCHEC « % » : refusé par « % » au lieu de « % » (%)',
                p_label, v_constraint, p_constraint, SQLERRM;
        END IF;
        SET CONSTRAINTS ALL DEFERRED;
        RAISE NOTICE 'ok  %', p_label;
        RETURN;
    END;
    RAISE EXCEPTION 'ÉCHEC « % » : accepté, alors que « % » devait refuser', p_label, p_constraint;
END $$;

-- Exécute `p_sql`, qui doit être accepté.
CREATE FUNCTION pg_temp.accepted(p_label text, p_sql text)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    SET CONSTRAINTS ALL IMMEDIATE;
    SET CONSTRAINTS ALL DEFERRED;
    RAISE NOTICE 'ok  %', p_label;
EXCEPTION WHEN OTHERS THEN
    RAISE EXCEPTION 'ÉCHEC « % » : %', p_label, SQLERRM;
END $$;

CREATE FUNCTION pg_temp.is_true(p_label text, p_value boolean)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    IF p_value IS NOT TRUE THEN
        RAISE EXCEPTION 'ÉCHEC « % »', p_label;
    END IF;
    RAISE NOTICE 'ok  %', p_label;
END $$;

-- Raccourci : l'uuid de la personne n° `n`.
CREATE FUNCTION pg_temp.p(n integer) RETURNS uuid LANGUAGE sql IMMUTABLE AS
$$ SELECT ('00000000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid $$;

\o /dev/null

-- Données communes ----------------------------------------------------------

INSERT INTO shared.countries (id, name, code) VALUES (9001, 'Pays', 'ZZ');
INSERT INTO shared.regions (id, name, code, country_id) VALUES (9001, 'Région', 'ZZ', 9001);
INSERT INTO shared.departments (id, name, code, region_id) VALUES (9001, 'Département', 'ZZZ', 9001);
INSERT INTO shared.municipalities (id, name, insee_code, department_id) VALUES (900001, 'Deshaies', 'ZZ001', 9001);
INSERT INTO shared.seasons (id, start_year, end_year) VALUES (9001, 2090, 2091);
INSERT INTO facilities.practice_sites (id, name, municipality_id) VALUES (9001, 'Site', 900001);
INSERT INTO finance.license_types (id, license_code, license_label) VALUES (9001, 'test', 'Test');
INSERT INTO directory.persons (ff2b_id, first_name, last_name, birthdate, status)
SELECT pg_temp.p(n), 'Prénom', 'Nom ' || n, '1990-01-01', 1 FROM generate_series(1, 9) n;
INSERT INTO iam.users (id, person_id, email, password, statut)
VALUES (pg_temp.p(901), pg_temp.p(9), 'tests-baseline@example.test', 'hash', 1);
INSERT INTO finance.licenses (id, license_type, person_id, season_id, request_date, license_status, practice_site_id)
SELECT pg_temp.p(100 + n), 9001, pg_temp.p(n), 9001, '2090-09-01', 'validée', 9001 FROM generate_series(1, 6) n;

-- Statuts réservés ----------------------------------------------------------

SELECT pg_temp.is_true('statuts réservés et leurs ids',
    (SELECT array_agg(id || code ORDER BY id) = '{1active,2deleted,3pending}' FROM directory.person_status)
    AND (SELECT array_agg(id || code ORDER BY id) = '{1active,2deleted,3invited}' FROM iam.users_status));
SELECT pg_temp.is_true('aucune table dans public',
    NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public'));

-- Licences et tarifs --------------------------------------------------------

SELECT pg_temp.refused('deux licences du même type la même saison',
    $$INSERT INTO finance.licenses (license_type, person_id, season_id, request_date, license_status, practice_site_id)
      VALUES (9001, pg_temp.p(1), 9001, '2090-10-01', 'demandée', 9001)$$,
    'licenses_person_season_type_key');
SELECT pg_temp.accepted('une licence reprise après une annulation',
    $$UPDATE finance.licenses SET license_status = 'annulée' WHERE id = pg_temp.p(106);
      INSERT INTO finance.licenses (license_type, person_id, season_id, request_date, license_status, practice_site_id)
      VALUES (9001, pg_temp.p(6), 9001, '2090-10-01', 'demandée', 9001)$$);
SELECT pg_temp.refused('une licence sans site',
    $$INSERT INTO finance.licenses (license_type, person_id, season_id, request_date, license_status)
      VALUES (9001, pg_temp.p(7), 9001, '2090-10-01', 'demandée')$$,
    'licenses_practice_site_required');
SELECT pg_temp.accepted('un tarif avec des centimes',
    $$INSERT INTO finance.license_type_prices (license_type_id, season_id, amount, currency) VALUES (9001, 9001, 25.50, 'EUR')$$);
SELECT pg_temp.refused('deux tarifs pour un type et une saison',
    $$INSERT INTO finance.license_type_prices (license_type_id, season_id, amount, currency) VALUES (9001, 9001, 30, 'EUR')$$,
    'license_type_prices_type_season_key');

-- Paiements -----------------------------------------------------------------

SELECT pg_temp.accepted('deux paiements en espèces, sans référence',
    $$INSERT INTO finance.payments (id, person_id, license_id, amount, currency, payment_method, payment_status, payment_date)
      SELECT pg_temp.p(200 + n), pg_temp.p(1), pg_temp.p(101), 10, 'EUR', 'especes', 'en_attente', now() FROM generate_series(1, 2) n$$);
SELECT pg_temp.accepted('historique d''un paiement',
    $$INSERT INTO finance.payments_history (payment_id, previous_status, new_status) VALUES (pg_temp.p(201), 'en_attente', 'valide')$$);

-- Séances -------------------------------------------------------------------

INSERT INTO sport.slots (id, site_id, season_id, start_at, end_at) VALUES (9001, 9001, 9001, '18:00', '20:00');
INSERT INTO sport.sessions (id, slot_id, duration) VALUES (9001, 9001, 120);
SELECT pg_temp.accepted('une séance d''essai, sans licence',
    $$INSERT INTO sport.session_participants (person_id, session_id) VALUES (pg_temp.p(7), 9001)$$);
SELECT pg_temp.refused('une séance avec la licence d''un autre',
    $$INSERT INTO sport.session_participants (person_id, session_id, license_id) VALUES (pg_temp.p(8), 9001, pg_temp.p(101))$$,
    'fk_session_participant_license_person');

-- Compétitions --------------------------------------------------------------

INSERT INTO sport.competition_formats (id, code, label) VALUES (9001, 'test', 'Test');
INSERT INTO sport.game_format (id, code, label) VALUES (9001, 'test', 'Test');
INSERT INTO sport.competition_participant_category (id, code, label) VALUES (9001, 'a', 'A'), (9002, 'b', 'B');
INSERT INTO sport.competitions (id, name, season_id, starts_on, ends_on, practice_site_id, director_id, format_id)
SELECT 9000 + n, 'Open ' || n, 9001, '2090-11-01', '2090-11-02', 9001, pg_temp.p(9), 9001 FROM generate_series(1, 2) n;
INSERT INTO sport.competition_participant (competition_id, person_id, category_id, license_id, status)
SELECT 9001, pg_temp.p(n), 9001, pg_temp.p(100 + n), 'accepted' FROM generate_series(1, 4) n;
INSERT INTO sport.competition_phases (id, competition_id, category_id, name, kind, position)
VALUES (9001, 9001, 9001, 'Poule A', 'pool', 1), (9002, 9001, 9002, 'Finale', 'knockout', 1), (9003, 9002, 9001, 'Poule', 'pool', 1);
INSERT INTO sport.competition_arbitrators (competition_id, person_id, is_main) VALUES (9001, pg_temp.p(8), true), (9001, pg_temp.p(1), false);

SELECT pg_temp.refused('une compétition qui finit avant de commencer',
    $$UPDATE sport.competitions SET ends_on = '2090-10-01' WHERE id = 9001$$, 'competitions_dates_check');
SELECT pg_temp.refused('deux inscriptions dans la même catégorie',
    $$INSERT INTO sport.competition_participant (competition_id, person_id, category_id, license_id) VALUES (9001, pg_temp.p(1), 9001, pg_temp.p(101))$$,
    'competition_participant_unique');
SELECT pg_temp.accepted('une inscription dans une autre catégorie',
    $$INSERT INTO sport.competition_participant (competition_id, person_id, category_id, license_id) VALUES (9001, pg_temp.p(1), 9002, pg_temp.p(101))$$);
SELECT pg_temp.refused('deux arbitres principaux',
    $$INSERT INTO sport.competition_arbitrators (competition_id, person_id, is_main) VALUES (9001, pg_temp.p(7), true)$$,
    'uq_competition_arbitrators_main');

-- Un match complet, de la planification au résultat
SELECT pg_temp.accepted('un match terminé, complet',
    $$INSERT INTO sport.games (id, competition_id, phase_id, arbitrator_id, format_id, date, status)
      VALUES (9001, 9001, 9001, pg_temp.p(8), 9001, now(), 'completed');
      INSERT INTO sport.game_side (id, game_id, side_number, person_id) VALUES (9001, 9001, 1, pg_temp.p(1)), (9002, 9001, 2, pg_temp.p(2));
      INSERT INTO sport.game_participant (game_side_id, person_id) VALUES (9001, pg_temp.p(1)), (9002, pg_temp.p(2));
      INSERT INTO sport.game_side_result (game_side_id, nieshs_scored, nieshs_conceded) VALUES (9001, 21, 15), (9002, 15, 21)$$);
SELECT pg_temp.is_true('le vainqueur se déduit du score',
    (SELECT array_agg(result ORDER BY game_side_id) = '{1,3}' FROM sport.game_side_result WHERE game_side_id IN (9001, 9002)));
SELECT pg_temp.refused('des scores qui se contredisent',
    'UPDATE sport.game_side_result SET nieshs_scored = 22 WHERE game_side_id = 9001', 'game_scores_reciprocal');
SELECT pg_temp.refused('un match terminé sans résultat',
    'DELETE FROM sport.game_side_result WHERE game_side_id = 9001', 'game_completed_results');
SELECT pg_temp.refused('un match terminé sans joueur',
    'DELETE FROM sport.game_participant WHERE game_side_id = 9001', 'game_completed_participants');
SELECT pg_temp.refused('un arbitre qui joue le match',
    'UPDATE sport.games SET arbitrator_id = pg_temp.p(1) WHERE id = 9001', 'game_arbitrator_not_player');
SELECT pg_temp.refused('un arbitre d''ailleurs',
    'UPDATE sport.games SET arbitrator_id = pg_temp.p(7) WHERE id = 9001', 'games_competition_arbitrator_fkey');
SELECT pg_temp.refused('la phase d''une autre compétition',
    'UPDATE sport.games SET phase_id = 9003 WHERE id = 9001', 'games_phase_competition_fkey');
SELECT pg_temp.refused('une phase sans compétition',
    $$INSERT INTO sport.games (phase_id, format_id, date) VALUES (9001, 9001, now())$$, 'games_phase_check');
SELECT pg_temp.refused('un joueur pas inscrit dans la catégorie de la phase',
    'UPDATE sport.games SET phase_id = 9002 WHERE id = 9001', 'game_players_registered');
SELECT pg_temp.refused('désinscrire un joueur qui a joué',
    'DELETE FROM sport.competition_participant WHERE person_id = pg_temp.p(2) AND competition_id = 9001', 'game_players_registered');
SELECT pg_temp.refused('un joueur qui n''est pas celui du côté',
    'INSERT INTO sport.game_participant (game_side_id, person_id) VALUES (9001, pg_temp.p(3))', 'game_side_players');
SELECT pg_temp.refused('un joueur pas inscrit à la compétition',
    $$INSERT INTO sport.games (id, competition_id, format_id, date) VALUES (9002, 9001, 9001, now());
      INSERT INTO sport.game_side (game_id, side_number, person_id) VALUES (9002, 1, pg_temp.p(5))$$,
    'game_players_registered');
SELECT pg_temp.accepted('un match amical, sans compétition ni inscription',
    $$INSERT INTO sport.games (id, format_id, date, arbitrator_id) VALUES (9003, 9001, now(), pg_temp.p(9));
      INSERT INTO sport.game_side (id, game_id, side_number, person_id) VALUES (9003, 9003, 1, pg_temp.p(5)), (9004, 9003, 2, pg_temp.p(6))$$);
SELECT pg_temp.refused('la même personne des deux côtés',
    'UPDATE sport.game_side SET person_id = pg_temp.p(5) WHERE id = 9004', 'game_player_one_side');

-- Seul un joueur accepté entre dans un match ; il peut ensuite abandonner
INSERT INTO sport.games (id, competition_id, phase_id, format_id, date) VALUES (9005, 9001, 9001, 9001, now());
INSERT INTO sport.game_side (id, game_id, side_number, person_id) VALUES (9007, 9005, 1, pg_temp.p(3));
SET CONSTRAINTS ALL IMMEDIATE;
SET CONSTRAINTS ALL DEFERRED;
SELECT pg_temp.refused('changer la catégorie d''une phase déjà jouée',
    'UPDATE sport.competition_phases SET category_id = 9002, position = 2 WHERE id = 9001', 'game_players_registered');
SELECT pg_temp.refused('un joueur dont l''inscription est en attente',
    $$UPDATE sport.competition_participant SET status = 'pending' WHERE competition_id = 9001 AND person_id = pg_temp.p(4);
      INSERT INTO sport.game_side (game_id, side_number, person_id) VALUES (9005, 2, pg_temp.p(4))$$,
    'game_players_registered');
SELECT pg_temp.refused('refuser l''inscription d''un joueur qui a un match',
    $$UPDATE sport.competition_participant SET status = 'declined' WHERE competition_id = 9001 AND person_id = pg_temp.p(3)$$,
    'game_players_registered');
SELECT pg_temp.accepted('un joueur qui abandonne, puis son match perdu par forfait',
    $$UPDATE sport.competition_participant SET status = 'withdrawn' WHERE competition_id = 9001 AND person_id = pg_temp.p(3);
      UPDATE sport.games SET status = 'forfeited', forfeited_side = 1 WHERE id = 9005$$);
SELECT pg_temp.refused('un nouveau match pour un joueur qui a abandonné',
    $$INSERT INTO sport.games (id, competition_id, phase_id, format_id, date) VALUES (9006, 9001, 9001, 9001, now());
      INSERT INTO sport.game_side (game_id, side_number, person_id) VALUES (9006, 1, pg_temp.p(3))$$,
    'game_players_registered');
SELECT pg_temp.accepted('le même joueur, de retour',
    $$UPDATE sport.competition_participant SET status = 'accepted' WHERE competition_id = 9001 AND person_id = pg_temp.p(3)$$);

-- Forfait
SELECT pg_temp.refused('un forfait sans dire qui',
    $$UPDATE sport.games SET status = 'forfeited' WHERE id = 9003$$, 'games_forfeited_side_check');
SELECT pg_temp.accepted('un forfait du côté 2',
    $$UPDATE sport.games SET status = 'forfeited', forfeited_side = 2 WHERE id = 9003$$);
SELECT pg_temp.refused('un côté forfait hors d''un forfait',
    'UPDATE sport.games SET forfeited_side = 1 WHERE id = 9001', 'games_forfeited_side_check');

-- Équipes
INSERT INTO sport.teams (id, competition_id, category_id, name) VALUES (9001, 9001, 9001, 'Rouges'), (9002, 9001, 9001, 'Bleus'), (9003, 9002, 9001, 'Verts');
SELECT pg_temp.accepted('des membres inscrits à la compétition',
    $$INSERT INTO sport.team_members (team_id, competition_id, category_id, person_id)
      VALUES (9001, 9001, 9001, pg_temp.p(1)), (9001, 9001, 9001, pg_temp.p(2)), (9002, 9001, 9001, pg_temp.p(3)), (9002, 9001, 9001, pg_temp.p(4))$$);
SELECT pg_temp.refused('un membre pas inscrit',
    'INSERT INTO sport.team_members (team_id, competition_id, category_id, person_id) VALUES (9001, 9001, 9001, pg_temp.p(5))',
    'team_members_participant_fkey');
SELECT pg_temp.refused('un membre inscrit ailleurs que son équipe',
    'INSERT INTO sport.team_members (team_id, competition_id, category_id, person_id) VALUES (9003, 9001, 9001, pg_temp.p(4))',
    'team_members_team_fkey');
SELECT pg_temp.accepted('un match par équipes',
    $$INSERT INTO sport.games (id, competition_id, phase_id, format_id, date) VALUES (9004, 9001, 9001, 9001, now());
      INSERT INTO sport.game_side (id, game_id, side_number, team_id) VALUES (9005, 9004, 1, 9001), (9006, 9004, 2, 9002);
      INSERT INTO sport.game_participant (game_side_id, person_id) VALUES (9005, pg_temp.p(1)), (9006, pg_temp.p(3))$$);
SELECT pg_temp.refused('un joueur qui n''est pas de l''équipe',
    'INSERT INTO sport.game_participant (game_side_id, person_id) VALUES (9005, pg_temp.p(4))', 'game_side_players');
SELECT pg_temp.refused('retirer de l''équipe un membre qui a joué',
    'DELETE FROM sport.team_members WHERE team_id = 9001 AND person_id = pg_temp.p(1)', 'game_side_players');
SELECT pg_temp.refused('l''équipe d''une autre compétition',
    'UPDATE sport.game_side SET team_id = 9003 WHERE id = 9006', 'game_teams_competition');
SELECT pg_temp.refused('refuser l''inscription d''un membre d''équipe qui a joué',
    $$UPDATE sport.competition_participant SET status = 'declined' WHERE competition_id = 9001 AND person_id = pg_temp.p(1) AND category_id = 9001;
      DELETE FROM sport.games WHERE id = 9001$$, 'game_players_registered');
SELECT pg_temp.accepted('supprimer un match et ses résultats', 'DELETE FROM sport.games WHERE id IN (9001, 9003, 9004, 9005)');
SELECT pg_temp.accepted('supprimer une compétition, ses équipes et ses inscriptions', 'DELETE FROM sport.competitions WHERE id = 9001');

-- Documents -----------------------------------------------------------------

INSERT INTO documents.document_types (id, code, label, requires_validation) VALUES (9001, 'cert', 'Certificat', true), (9002, 'regl', 'Règlement', false);
INSERT INTO documents.documents (id, title, document_type_id)
SELECT pg_temp.p(300 + n), 'Document ' || n, CASE n WHEN 1 THEN 9001 ELSE 9002 END FROM generate_series(1, 6) n;
INSERT INTO documents.document_versions (id, document_id, version_number, filename, storage_path, mime_type, file_size, hash)
SELECT pg_temp.p(400 + n), pg_temp.p(300 + n), 1, 'f.docx', 'test/' || n,
       'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 10, repeat('a', 64)
FROM generate_series(1, 6) n;
SELECT pg_temp.is_true('un document est restreint par défaut',
    (SELECT visibility = 'restricted' FROM documents.documents WHERE id = pg_temp.p(301)));
SELECT pg_temp.is_true('la validation dépend du type',
    (SELECT array_agg(validation_status ORDER BY id) = '{pending,not_required}' FROM documents.document_versions WHERE id IN (pg_temp.p(401), pg_temp.p(402))));
SELECT pg_temp.refused('un refus sans motif',
    $$UPDATE documents.document_versions SET validation_status = 'rejected', decided_at = now() WHERE id = pg_temp.p(401)$$,
    'document_versions_rejection_check');
SELECT pg_temp.refused('une décision sans date',
    $$UPDATE documents.document_versions SET validation_status = 'accepted' WHERE id = pg_temp.p(401)$$,
    'document_versions_decision_check');
SELECT pg_temp.accepted('un justificatif accepté',
    $$UPDATE documents.document_versions SET validation_status = 'accepted', decided_at = now(), decided_by = pg_temp.p(901) WHERE id = pg_temp.p(401)$$);
SELECT pg_temp.accepted('une deuxième version',
    $$INSERT INTO documents.document_versions (document_id, version_number, filename, storage_path, mime_type, file_size, hash)
      VALUES (pg_temp.p(301), 2, 'g.pdf', 'test/v2', 'application/pdf', 10, repeat('b', 64))$$);
SELECT pg_temp.is_true('une nouvelle version est à valider de nouveau',
    (SELECT validation_status = 'pending' FROM documents.document_versions WHERE storage_path = 'test/v2'));
SELECT pg_temp.refused('remplacer le fichier d''une version acceptée',
    $$UPDATE documents.document_versions SET hash = repeat('c', 64) WHERE id = pg_temp.p(401)$$, 'document_versions_file_frozen');
SELECT pg_temp.accepted('ranger le fichier ailleurs',
    $$UPDATE documents.document_versions SET storage_path = 'test/deplace' WHERE id = pg_temp.p(401)$$);
UPDATE documents.documents SET document_type_id = 9001 WHERE id = pg_temp.p(302);
SELECT pg_temp.is_true('changer de type pour un type à valider',
    (SELECT validation_status = 'pending' FROM documents.document_versions WHERE id = pg_temp.p(402)));
UPDATE documents.documents SET document_type_id = 9002 WHERE id = pg_temp.p(302);
UPDATE documents.documents SET document_type_id = 9002 WHERE id = pg_temp.p(301);
SELECT pg_temp.is_true('changer pour un type sans validation, en gardant les décisions',
    (SELECT array_agg(validation_status ORDER BY id) = '{accepted,not_required}' FROM documents.document_versions WHERE id IN (pg_temp.p(401), pg_temp.p(402))));
SELECT pg_temp.refused('deux documents pour le même fichier',
    $$INSERT INTO documents.document_versions (document_id, version_number, filename, storage_path, mime_type, file_size, hash)
      VALUES (pg_temp.p(302), 2, 'g.pdf', 'test/v2', 'application/pdf', 10, repeat('b', 64))$$,
    'document_versions_storage_path_key');

-- Anonymisation -------------------------------------------------------------
-- 1 : certificat de la personne ; 2 : document de sa licence ; 3 : partagé avec
-- une autre personne ; 4 : facture ; 5 : aussi à un site ; 6 : à quelqu'un d'autre.

INSERT INTO sport.players (id, person_id) VALUES (pg_temp.p(501), pg_temp.p(1)), (pg_temp.p(502), pg_temp.p(2));
SELECT pg_temp.is_true('un nouveau joueur a un ELO', (SELECT elo = 1000 FROM sport.players WHERE id = pg_temp.p(501)));
INSERT INTO sport.player_medical_information (player_id, allergies) VALUES (pg_temp.p(501), 'x'), (pg_temp.p(502), 'y');
INSERT INTO documents.documents_persons (document_id, person_id)
VALUES (pg_temp.p(301), pg_temp.p(1)), (pg_temp.p(303), pg_temp.p(1)), (pg_temp.p(303), pg_temp.p(2)),
       (pg_temp.p(304), pg_temp.p(1)), (pg_temp.p(305), pg_temp.p(1)), (pg_temp.p(306), pg_temp.p(2));
UPDATE finance.licenses SET document_id = pg_temp.p(302) WHERE id = pg_temp.p(101);
UPDATE finance.payments SET invoice_document = pg_temp.p(304) WHERE id = pg_temp.p(201);
INSERT INTO documents.documents_practices_sites (document_id, practice_site_id) VALUES (pg_temp.p(305), 9001);

UPDATE directory.persons SET status = 2, first_name = NULL, last_name = NULL, birthdate = NULL WHERE ff2b_id = pg_temp.p(1);
SELECT pg_temp.is_true('l''anonymisation efface les données de santé, et elles seules',
    (SELECT array_agg(player_id) = ARRAY[pg_temp.p(502)] FROM sport.player_medical_information
     WHERE player_id IN (pg_temp.p(501), pg_temp.p(502))));
SELECT pg_temp.is_true('l''anonymisation met à la corbeille les documents de la personne seule',
    (SELECT array_agg(id ORDER BY id) = ARRAY[pg_temp.p(301), pg_temp.p(302)] FROM documents.documents WHERE deleted_at IS NOT NULL));
SELECT pg_temp.refused('une licence pour une personne anonymisée',
    $$INSERT INTO finance.licenses (license_type, person_id, season_id, request_date, license_status, practice_site_id)
      VALUES (9001, pg_temp.p(1), 9001, '2090-10-01', 'demandée', 9001)$$, 'licenses_person_not_anonymized');
SELECT pg_temp.refused('des données de santé pour une personne anonymisée',
    $$INSERT INTO sport.player_medical_information (player_id, allergies) VALUES (pg_temp.p(501), 'x')$$, 'anonymized_person_data');
SELECT pg_temp.refused('un document pour une personne anonymisée',
    'INSERT INTO documents.documents_persons (document_id, person_id) VALUES (pg_temp.p(306), pg_temp.p(1))', 'anonymized_person_data');
SELECT pg_temp.refused('un document pour la licence d''une personne anonymisée',
    'INSERT INTO documents.documents_licenses (document_id, license_id) VALUES (pg_temp.p(306), pg_temp.p(101))', 'anonymized_person_data');
SELECT pg_temp.refused('un certificat pour la licence d''une personne anonymisée',
    'UPDATE finance.licenses SET document_id = pg_temp.p(306) WHERE id = pg_temp.p(101)', 'licenses_person_not_anonymized');
SELECT pg_temp.accepted('terminer la licence d''une personne anonymisée',
    $$UPDATE finance.licenses SET license_status = 'expirée', document_id = NULL WHERE id = pg_temp.p(101)$$);
SELECT pg_temp.refused('une anonymisation annulée',
    $$UPDATE directory.persons SET status = 1, first_name = 'a', last_name = 'b', birthdate = '2000-01-01' WHERE ff2b_id = pg_temp.p(1)$$,
    'persons_anonymized_final');
SELECT pg_temp.refused('un log modifié',
    $$INSERT INTO audit.logs (action, schema_name, table_name) VALUES ('READ', 'a', 'b'); DELETE FROM audit.logs$$, 'logs_append_only');

\o
ROLLBACK;
\echo Tous les tests passent.
