-- Verify ff2b_db:persons_unique_email on pg

BEGIN;

DO $$
BEGIN
    -- Colonnes facultatives
    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'directory'
          AND table_name = 'persons'
          AND column_name IN ('email', 'phone_number', 'last_name', 'first_name', 'birthdate')
          AND is_nullable = 'NO'
    ) THEN
        RAISE EXCEPTION 'directory.persons.email / phone_number doivent être nullables';
    END IF;

    -- Index unique sur l'email
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index i
        JOIN pg_class c ON c.oid = i.indexrelid
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'directory'
          AND c.relname = 'uq_persons_email'
          AND i.indisunique
    ) THEN
        RAISE EXCEPTION 'Index unique manquant : directory.uq_persons_email';
    END IF;

    -- Index de recherche sur le téléphone
    IF to_regclass('directory.idx_persons_phone_number') IS NULL THEN
        RAISE EXCEPTION 'Index manquant : directory.idx_persons_phone_number';
    END IF;
END
$$;

ROLLBACK;
