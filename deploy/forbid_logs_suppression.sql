-- Deploy ff2b_db:forbid_logs_suppression to pg

BEGIN;

-- Un log d'audit s'ajoute, mais ne se modifie ni ne se supprime jamais.
CREATE FUNCTION audit.logs_forbid_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'Un log d''audit ne peut être ni modifié ni supprimé.'
    USING ERRCODE = 'restrict_violation', CONSTRAINT = 'logs_append_only';
END $$;

CREATE TRIGGER logs_append_only
  BEFORE UPDATE OR DELETE ON audit.logs
  FOR EACH ROW EXECUTE FUNCTION audit.logs_forbid_change();

-- TRUNCATE ne déclenche pas les triggers FOR EACH ROW. Donc on créer un trigger spécial.
CREATE TRIGGER logs_no_truncate
  BEFORE TRUNCATE ON audit.logs
  FOR EACH STATEMENT EXECUTE FUNCTION audit.logs_forbid_change();

COMMIT;
