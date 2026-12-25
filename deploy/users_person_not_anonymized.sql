-- Deploy ff2b_db:users_person_not_anonymized to pg
-- requires: iam_anonymization_users

BEGIN;

CREATE FUNCTION iam.forbid_user_for_anonymized_person()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_status smallint;
BEGIN
    -- Un compte anonymisé n'a plus de personne : rien à vérifier.
    IF NEW.person_id IS NULL THEN
        RETURN NEW;
    END IF;

    -- FOR SHARE bloque une anonymisation concurrente jusqu'à la fin de la
    -- transaction.
    SELECT p.status
    INTO v_status
    FROM directory.persons p
    WHERE p.ff2b_id = NEW.person_id
    FOR SHARE;

    IF v_status = 2 THEN
        RAISE EXCEPTION 'La personne % est anonymisée : elle ne peut pas avoir de compte.',
            NEW.person_id
            USING ERRCODE = 'foreign_key_violation',
                  CONSTRAINT = 'users_person_not_anonymized';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER users_person_not_anonymized
    BEFORE INSERT OR UPDATE OF person_id ON iam.users
    FOR EACH ROW
    EXECUTE FUNCTION iam.forbid_user_for_anonymized_person();

COMMIT;
