-- Deploy ff2b_db:reference_statuses to pg
-- requires: persons_identity_check
-- requires: iam_anonymization_users

-- Fige les statuts de référence des personnes et des comptes, avec leurs ids.
--
-- Le statut « deleted » d'une personne doit avoir l'id 2 : la contrainte
-- chk_persons_identity, les triggers licenses_person_not_anonymized et
-- users_person_not_anonymized, et l'API (DELETED_PERSON_STATUS) comptent sur
-- cette valeur. Jusqu'ici, seul le seed de l'API remplissait ces tables, et
-- l'id 2 n'était que l'effet de l'ordre d'insertion.
--
-- Une base qui a déjà ces lignes ne change pas (ON CONFLICT DO NOTHING) ; si
-- « deleted » y a un autre id, le déploiement échoue au lieu de laisser
-- l'anonymisation poser le mauvais statut.

BEGIN;

INSERT INTO directory.person_status (id, code, label, description)
OVERRIDING SYSTEM VALUE
VALUES
    (1, 'active', 'Actif', 'Personne active dans l’association.'),
    (2, 'deleted', 'Supprimée', 'Personne supprimée de la FF2B.'),
    (3, 'pending', 'En attente', 'Dossier en attente de validation.')
ON CONFLICT DO NOTHING;

INSERT INTO iam.users_status (id, code, label)
OVERRIDING SYSTEM VALUE
VALUES
    (1, 'active', 'Actif'),
    (2, 'deleted', 'Anonymisé')
ON CONFLICT DO NOTHING;

-- Les identities reprennent après les ids posés à la main.
SELECT setval(
    pg_get_serial_sequence('directory.person_status', 'id'),
    (SELECT max(id) FROM directory.person_status)
);
SELECT setval(
    pg_get_serial_sequence('iam.users_status', 'id'),
    (SELECT max(id) FROM iam.users_status)
);

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM directory.person_status WHERE id = 2 AND code = 'deleted'
    ) THEN
        RAISE EXCEPTION 'directory.person_status : le statut « deleted » doit avoir l''id 2.';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM iam.users_status WHERE id = 2 AND code = 'deleted'
    ) THEN
        RAISE EXCEPTION 'iam.users_status : le statut « deleted » doit avoir l''id 2.';
    END IF;
END $$;

-- Les statuts dont dépendent la base et l'API ne se suppriment pas, et
-- gardent leur id et leur code. Leur libellé reste modifiable.
CREATE FUNCTION shared.forbid_reserved_status_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.code IN ('active', 'deleted')
       AND (TG_OP = 'DELETE' OR NEW.id <> OLD.id OR NEW.code <> OLD.code) THEN
        RAISE EXCEPTION 'Le statut « % » de %.% est réservé : il ne peut être ni supprimé, ni changer d''id ou de code.',
            OLD.code, TG_TABLE_SCHEMA, TG_TABLE_NAME
            USING ERRCODE = 'restrict_violation',
                  CONSTRAINT = TG_TABLE_NAME || '_reserved';
    END IF;
    RETURN CASE TG_OP WHEN 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

CREATE TRIGGER person_status_reserved
    BEFORE UPDATE OR DELETE ON directory.person_status
    FOR EACH ROW
    EXECUTE FUNCTION shared.forbid_reserved_status_change();

CREATE TRIGGER users_status_reserved
    BEFORE UPDATE OR DELETE ON iam.users_status
    FOR EACH ROW
    EXECUTE FUNCTION shared.forbid_reserved_status_change();

COMMIT;
