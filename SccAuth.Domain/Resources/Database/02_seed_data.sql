-- =========================
-- INSERT DEFAULT ROLES
-- =========================
INSERT INTO roles (name, display_name, description, is_system_role)
VALUES
    ('super_admin', 'Super Administrator', 'Full system access with all permissions', true),
    ('admin',       'Administrator',       'Administrative access to manage users and roles', true),
    ('user',        'User',                'Standard user access', true),
    ('guest',       'Guest',               'Limited guest access', true)
ON CONFLICT (name) DO NOTHING;


-- =========================
-- INSERT DEFAULT PERMISSIONS
-- =========================
INSERT INTO permissions (name, display_name, description, resource, action, is_system_permission)
VALUES
    ('users.create',  'Create Users',  'Can create new users',       'users', 'create', true),
    ('users.read',    'View Users',    'Can view user information',   'users', 'read',   true),
    ('users.update',  'Update Users',  'Can update user information', 'users', 'update', true),
    ('users.delete',  'Delete Users',  'Can delete users',            'users', 'delete', true),
    ('users.list',    'List Users',    'Can list all users',          'users', 'list',   true),

    ('roles.create',  'Create Roles',  'Can create new roles',        'roles', 'create', true),
    ('roles.read',    'View Roles',    'Can view role information',    'roles', 'read',   true),
    ('roles.update',  'Update Roles',  'Can update role information',  'roles', 'update', true),
    ('roles.delete',  'Delete Roles',  'Can delete roles',             'roles', 'delete', true),
    ('roles.list',    'List Roles',    'Can list all roles',           'roles', 'list',   true),

    ('permissions.create', 'Create Permissions', 'Can create new permissions',        'permissions', 'create', true),
    ('permissions.read',   'View Permissions',   'Can view permission information',    'permissions', 'read',   true),
    ('permissions.update', 'Update Permissions', 'Can update permission information',  'permissions', 'update', true),
    ('permissions.delete', 'Delete Permissions', 'Can delete permissions',             'permissions', 'delete', true),
    ('permissions.list',   'List Permissions',   'Can list all permissions',           'permissions', 'list',   true),

    ('user_roles.assign', 'Assign Roles',     'Can assign roles to users',          'user_roles', 'assign', true),
    ('user_roles.revoke', 'Revoke Roles',     'Can revoke roles from users',         'user_roles', 'revoke', true),
    ('user_roles.list',   'List User Roles',  'Can list user role assignments',      'user_roles', 'list',   true),

    ('role_permissions.assign', 'Assign Permissions',      'Can assign permissions to roles',          'role_permissions', 'assign', true),
    ('role_permissions.revoke', 'Revoke Permissions',      'Can revoke permissions from roles',         'role_permissions', 'revoke', true),
    ('role_permissions.list',   'List Role Permissions',   'Can list role permission assignments',      'role_permissions', 'list',   true),

    ('auth.login',   'Login',          'Can login to the system',               'auth', 'login',   true),
    ('auth.logout',  'Logout',         'Can logout from the system',             'auth', 'logout',  true),
    ('auth.refresh', 'Refresh Token',  'Can refresh authentication token',       'auth', 'refresh', true),

    ('profile.read',   'View Profile',   'Can view own profile',    'profile', 'read',   true),
    ('profile.update', 'Update Profile', 'Can update own profile',  'profile', 'update', true)
ON CONFLICT (name) DO NOTHING;


-- =========================
-- ASSIGN ALL PERMISSIONS TO SUPER_ADMIN
-- =========================
INSERT INTO role_permissions (role_id, permission_id, granted_at)
SELECT r.role_id, p.permission_id, CURRENT_TIMESTAMP
FROM roles r
CROSS JOIN permissions p
WHERE r.name = 'super_admin'
ON CONFLICT (role_id, permission_id) DO NOTHING;


-- =========================
-- ASSIGN ADMIN PERMISSIONS
-- =========================
INSERT INTO role_permissions (role_id, permission_id, granted_at)
SELECT r.role_id, p.permission_id, CURRENT_TIMESTAMP
FROM roles r
JOIN permissions p ON p.name IN (
    'users.create', 'users.read', 'users.update', 'users.list',
    'roles.read', 'roles.list',
    'permissions.read', 'permissions.list',
    'user_roles.assign', 'user_roles.revoke', 'user_roles.list',
    'auth.login', 'auth.logout', 'auth.refresh',
    'profile.read', 'profile.update'
)
WHERE r.name = 'admin'
ON CONFLICT (role_id, permission_id) DO NOTHING;


-- =========================
-- ASSIGN USER PERMISSIONS
-- =========================
INSERT INTO role_permissions (role_id, permission_id, granted_at)
SELECT r.role_id, p.permission_id, CURRENT_TIMESTAMP
FROM roles r
JOIN permissions p ON p.name IN (
    'auth.login', 'auth.logout', 'auth.refresh',
    'profile.read', 'profile.update'
)
WHERE r.name = 'user'
ON CONFLICT (role_id, permission_id) DO NOTHING;


-- =========================
-- ASSIGN GUEST PERMISSIONS
-- =========================
INSERT INTO role_permissions (role_id, permission_id, granted_at)
SELECT r.role_id, p.permission_id, CURRENT_TIMESTAMP
FROM roles r
JOIN permissions p ON p.name IN (
    'auth.login', 'profile.read'
)
WHERE r.name = 'guest'
ON CONFLICT (role_id, permission_id) DO NOTHING;


-- =========================
-- CREATE DEFAULT ADMIN USER
-- =========================
INSERT INTO users (username, email, password_hash, first_name, last_name, is_email_verified, email_verified_at)
VALUES (
    'admin',
    'admin@sccauth.local',
    '$2a$11$8K1p/a0dL3LkW3lKJCJHqOz7xHnHDCvV6FVhKvBvGqLYJlJe.hkHS',
    'System',
    'Administrator',
    true,
    CURRENT_TIMESTAMP
)
ON CONFLICT (username) DO NOTHING;


-- =========================
-- ASSIGN SUPER_ADMIN ROLE TO ADMIN USER
-- =========================
INSERT INTO user_roles (user_id, role_id, assigned_at)
SELECT u.user_id, r.role_id, CURRENT_TIMESTAMP
FROM users u
JOIN roles r ON r.name = 'super_admin'
WHERE u.username = 'admin'
ON CONFLICT (user_id, role_id) DO NOTHING;
