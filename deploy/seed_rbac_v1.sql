-- Deploy ff2b_db:seed_rbac_v1 to pg
-- requires: iam_permissions
-- requires: iam_users_roles_scope
-- Les 4 profils de la V1 et leurs permissions (matrice FF2B).

BEGIN;

INSERT INTO iam.access_roles (code, label) VALUES
    ('visitor',          'Visiteur public'),
    ('licensee',         'Pratiquant licencié'),
    ('referent',         'Référent local'),
    ('functional_admin', 'Administrateur fonctionnel FF2B')
ON CONFLICT (code) DO NOTHING;

INSERT INTO iam.permissions (code, label) VALUES
    ('public.read',     'Consulter les informations publiques'),
    ('self.read',       'Consulter ses données personnelles'),
    ('self.update',     'Modifier ses données autorisées'),
    ('licensees.read',  'Consulter les données des licenciés'),
    ('licensees.write', 'Créer / modifier un licencié'),
    ('sites.manage',    'Gérer sites et créneaux'),
    ('accounts.manage', 'Gérer comptes et rôles')
ON CONFLICT (code) DO NOTHING;

INSERT INTO iam.role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM (VALUES
    ('visitor',          'public.read'),
    ('licensee',         'public.read'),
    ('licensee',         'self.read'),
    ('licensee',         'self.update'),
    ('referent',         'public.read'),
    ('referent',         'self.read'),
    ('referent',         'self.update'),
    ('referent',         'licensees.read'),   -- limite a son site
    ('referent',         'sites.manage'),     -- limite a son site
    ('functional_admin', 'public.read'),
    ('functional_admin', 'self.read'),
    ('functional_admin', 'self.update'),
    ('functional_admin', 'licensees.read'),
    ('functional_admin', 'licensees.write'),
    ('functional_admin', 'sites.manage'),
    ('functional_admin', 'accounts.manage')
) AS v(role_code, perm_code)
JOIN iam.access_roles r ON r.code = v.role_code
JOIN iam.permissions  p ON p.code = v.perm_code
ON CONFLICT DO NOTHING;

COMMIT;
