-- Deploy ff2b_db:users_roles_no_overlap to pg
-- requires: iam_users_roles_scope

BEGIN;

-- Égalité sur uuid et integer dans un index GiST (extension « trusted »).
CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;

-- Un compte ne peut pas avoir deux fois le même rôle, au même endroit, sur
-- des périodes qui se chevauchent. Un rôle révoqué ne compte plus : on peut le
-- redonner. ends_at NULL = sans fin (borne infinie du tstzrange).
-- site_id NULL (rôle global) est ramené à 0 : sans ça, NULL <> NULL et deux
-- rôles globaux identiques ne seraient jamais en conflit.
ALTER TABLE iam.users_roles
  ADD CONSTRAINT users_roles_no_overlap
  EXCLUDE USING gist (
    user_id WITH =,
    role_id WITH =,
    (COALESCE(site_id, 0)) WITH =,
    tstzrange(starts_at, ends_at, '[)') WITH &&
  )
  WHERE (revoked_at IS NULL);

COMMIT;
