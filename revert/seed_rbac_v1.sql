-- Revert ff2b_db:seed_rbac_v1 from pg
-- Les liens iam.role_permissions partent avec les permissions (ON DELETE CASCADE).
-- Un role deja attribue a un compte est conserve.

BEGIN;

DELETE FROM iam.permissions
WHERE code IN ('public.read', 'self.read', 'self.update',
               'licensees.read', 'licensees.write', 'sites.manage', 'accounts.manage');

DELETE FROM iam.access_roles r
WHERE r.code IN ('visitor', 'licensee', 'referent', 'functional_admin')
  AND NOT EXISTS (SELECT 1 FROM iam.users_roles ur WHERE ur.role_id = r.id);

COMMIT;
