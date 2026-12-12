-- Revert ff2b_db:location-enhancement from pg

BEGIN;

-- Restauration de la colonne zip_code sur municipalities.
-- Une commune pouvant désormais avoir plusieurs codes postaux, on ne garde
-- que le plus petit ; les codes supplémentaires sont perdus au revert.
ALTER TABLE shared.municipalities ADD COLUMN zip_code TEXT;

UPDATE shared.municipalities m
SET zip_code = z.zip_code
FROM (
    SELECT municipality_id, MIN(zip_code) AS zip_code
    FROM shared.municipality_zip_codes
    GROUP BY municipality_id
) z
WHERE z.municipality_id = m.id;

-- Les communes sans code postal reçoivent une chaîne vide pour rétablir NOT NULL
UPDATE shared.municipalities SET zip_code = '' WHERE zip_code IS NULL;

ALTER TABLE shared.municipalities ALTER COLUMN zip_code SET NOT NULL;

COMMENT ON COLUMN shared.municipalities.zip_code IS 'Postal code.';

DROP TABLE shared.municipality_zip_codes;

-- Renommage department_id -> departement_id
ALTER TABLE shared.municipalities
  RENAME CONSTRAINT municipalities_department_id_fkey TO municipalities_departement_id_fkey;
ALTER TABLE shared.municipalities RENAME COLUMN department_id TO departement_id;

-- insee_code : retour à VARCHAR(10) nullable, index non unique
ALTER TABLE shared.municipalities
  DROP CONSTRAINT municipalities_insee_code_key,
  ALTER COLUMN insee_code DROP NOT NULL,
  ALTER COLUMN insee_code TYPE VARCHAR(10);
CREATE INDEX idx_municipalities_insee_code ON shared.municipalities (insee_code);

-- Contraintes d'unicité -> index simples
ALTER TABLE shared.regions DROP CONSTRAINT regions_country_code_key;
CREATE INDEX idx_regions_code ON shared.regions (code);

ALTER TABLE shared.departments DROP CONSTRAINT departments_code_key;
CREATE INDEX idx_departments_code ON shared.departments (code);

ALTER TABLE shared.countries DROP CONSTRAINT countries_code_key;
CREATE INDEX idx_countries_code ON shared.countries (code);

COMMIT;
