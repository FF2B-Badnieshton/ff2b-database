-- Deploy ff2b_db:location-enhancement to pg

BEGIN;

DROP INDEX shared.idx_countries_code;
ALTER TABLE shared.countries ADD CONSTRAINT countries_code_key UNIQUE (code);

DROP INDEX shared.idx_departments_code;
ALTER TABLE shared.departments ADD CONSTRAINT departments_code_key UNIQUE (code);

DROP INDEX shared.idx_regions_code;
ALTER TABLE shared.regions ADD CONSTRAINT regions_country_code_key UNIQUE (country_id, code);

DROP INDEX shared.idx_municipalities_insee_code;
ALTER TABLE shared.municipalities
  ALTER COLUMN insee_code TYPE varchar(5),
  ALTER COLUMN insee_code SET NOT NULL,
  ADD CONSTRAINT municipalities_insee_code_key UNIQUE (insee_code);

ALTER TABLE shared.municipalities RENAME COLUMN departement_id TO department_id;
ALTER TABLE shared.municipalities
  RENAME CONSTRAINT municipalities_departement_id_fkey TO municipalities_department_id_fkey;

CREATE TABLE shared.municipality_zip_codes (
  municipality_id integer NOT NULL
    REFERENCES shared.municipalities(id) ON DELETE CASCADE,
  zip_code varchar(5) NOT NULL,
  PRIMARY KEY (municipality_id, zip_code)
);

CREATE INDEX idx_municipality_zip_codes_zip_code
  ON shared.municipality_zip_codes (zip_code);

INSERT INTO shared.municipality_zip_codes (municipality_id, zip_code)
SELECT id, zip_code FROM shared.municipalities WHERE zip_code IS NOT NULL;

ALTER TABLE shared.municipalities DROP COLUMN zip_code;

COMMIT;
