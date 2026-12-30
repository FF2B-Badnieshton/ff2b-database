-- Revert ff2b_db:baseline from pg

-- ATTENTION : supprime toutes les données de la base.
--
-- Les extensions restent : une autre partie de la base peut s'en servir, et le
-- change les accepte déjà installées.

BEGIN;

DROP SCHEMA audit, volunteering, governance, sport, finance, documents, iam, facilities, directory, shared CASCADE;

DROP TYPE
    public.licence_status,
    public.contact_origin,
    public.seance_status,
    public.payments_method,
    public.payments_status,
    public.game_status,
    public.player_contact_type;

COMMIT;
