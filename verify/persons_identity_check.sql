-- Verify ff2b_db:persons_identity_check on pg

BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint c
        JOIN pg_class t ON t.oid = c.conrelid
        JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = 'directory'
          AND t.relname = 'persons'
          AND c.conname = 'chk_persons_identity'
          AND c.contype = 'c'
    ) THEN
        RAISE EXCEPTION 'Contrainte manquante : directory.persons.chk_persons_identity';
    END IF;
END
$$;

ROLLBACK;
