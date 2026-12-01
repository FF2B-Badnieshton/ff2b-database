-- Verify ff2b_db:create-schemas on pg

BEGIN;

SELECT 
    expected.schema_name,
    CASE 
        WHEN n.nspname IS NOT NULL THEN 'CREATED' 
        ELSE 'MISSING' 
    END AS status,
    pg_catalog.obj_description(n.oid, 'pg_namespace') AS description
FROM (
    VALUES 
        ('shared'),
        ('iam'),
        ('directory'),
        ('governance'),
        ('facilities'),
        ('sport'),
        ('finance'),
        ('documents'),
        ('audit')
) AS expected(schema_name)
LEFT JOIN pg_catalog.pg_namespace n 
    ON n.nspname = expected.schema_name
ORDER BY expected.schema_name;

ROLLBACK;
