-- Insert default roles
INSERT INTO roles (id, name, display_name, description, is_system_role) VALUES
    ('00000000-0000-0000-0000-000000000001', 'super_admin', 'Super Administrator', 'Full system access with all permissions', true),
    ('00000000-0000-0000-0000-000000000002', 'admin', 'Administrator', 'Administrative access to manage users and roles', true),
    ('00000000-0000-0000-0000-000000000003', 'user', 'User', 'Standard user access', true),
    ('00000000-0000-0000-0000-000000000004', 'guest', 'Guest', 'Limited guest access', true)
ON CONFLICT (name) DO NOTHING;

-- Insert default permissions
INSERT INTO permissions (name, display_name, description, resource, action, is_system_permission) VALUES
    -- User Management
    ('users.create', 'Create Users', 'Can create new users', 'users', 'create', true),
    ('users.read', 'View Users', 'Can view user information', 'users', 'read', true),
    ('users.update', 'Update Users', 'Can update user information', 'users', 'update', true),
    ('users.delete', 'Delete Users', 'Can delete users', 'users', 'delete', true),
    ('users.list', 'List Users', 'Can list all users', 'users', 'list', true),
    
    -- Role Management
    ('roles.create', 'Create Roles', 'Can create new roles', 'roles', 'create', true),
    ('roles.read', 'View Roles', 'Can view role information', 'roles', 'read', true),
    ('roles.update', 'Update Roles', 'Can update role information', 'roles', 'update', true),
    ('roles.delete', 'Delete Roles', 'Can delete roles', 'roles', 'delete', true),
    ('roles.list', 'List Roles', 'Can list all roles', 'roles', 'list', true),
    
    -- Permission Management
    ('permissions.create', 'Create Permissions', 'Can create new permissions', 'permissions', 'create', true),
    ('permissions.read', 'View Permissions', 'Can view permission information', 'permissions', 'read', true),
    ('permissions.update', 'Update Permissions', 'Can update permission information', 'permissions', 'update', true),
    ('permissions.delete', 'Delete Permissions', 'Can delete permissions', 'permissions', 'delete', true),
    ('permissions.list', 'List Permissions', 'Can list all permissions', 'permissions', 'list', true),
    
    -- User Role Assignment
    ('user_roles.assign', 'Assign Roles', 'Can assign roles to users', 'user_roles', 'assign', true),
    ('user_roles.revoke', 'Revoke Roles', 'Can revoke roles from users', 'user_roles', 'revoke', true),
    ('user_roles.list', 'List User Roles', 'Can list user role assignments', 'user_roles', 'list', true),
    
    -- Role Permission Assignment
    ('role_permissions.assign', 'Assign Permissions', 'Can assign permissions to roles', 'role_permissions', 'assign', true),
    ('role_permissions.revoke', 'Revoke Permissions', 'Can revoke permissions from roles', 'role_permissions', 'revoke', true),
    ('role_permissions.list', 'List Role Permissions', 'Can list role permission assignments', 'role_permissions', 'list', true),
    
    -- Authentication & Sessions
    ('auth.login', 'Login', 'Can login to the system', 'auth', 'login', true),
    ('auth.logout', 'Logout', 'Can logout from the system', 'auth', 'logout', true),
    ('auth.refresh', 'Refresh Token', 'Can refresh authentication token', 'auth', 'refresh', true),
    
    -- Profile Management
    ('profile.read', 'View Profile', 'Can view own profile', 'profile', 'read', true),
    ('profile.update', 'Update Profile', 'Can update own profile', 'profile', 'update', true)
ON CONFLICT (name) DO NOTHING;

-- Assign all permissions to super_admin role
INSERT INTO role_permissions (role_id, permission_id)
SELECT '00000000-0000-0000-0000-000000000001', id FROM permissions
ON CONFLICT DO NOTHING;

-- Assign admin permissions to admin role
INSERT INTO role_permissions (role_id, permission_id)
SELECT '00000000-0000-0000-0000-000000000002', id FROM permissions
WHERE name IN (
    'users.create', 'users.read', 'users.update', 'users.list',
    'roles.read', 'roles.list',
    'permissions.read', 'permissions.list',
    'user_roles.assign', 'user_roles.revoke', 'user_roles.list',
    'auth.login', 'auth.logout', 'auth.refresh',
    'profile.read', 'profile.update'
)
ON CONFLICT DO NOTHING;

-- Assign basic permissions to user role
INSERT INTO role_permissions (role_id, permission_id)
SELECT '00000000-0000-0000-0000-000000000003', id FROM permissions
WHERE name IN (
    'auth.login', 'auth.logout', 'auth.refresh',
    'profile.read', 'profile.update'
)
ON CONFLICT DO NOTHING;

-- Assign minimal permissions to guest role
INSERT INTO role_permissions (role_id, permission_id)
SELECT '00000000-0000-0000-0000-000000000004', id FROM permissions
WHERE name IN ('auth.login', 'profile.read')
ON CONFLICT DO NOTHING;

-- Create default super admin user (password: Admin@123)
-- Note: This is a bcrypt hash of "Admin@123" - CHANGE THIS IN PRODUCTION!
INSERT INTO users (id, username, email, password_hash, first_name, last_name, is_active, is_email_verified, email_verified_at)
VALUES (
    '00000000-0000-0000-0000-000000000001',
    'admin',
    'admin@sccauth.local',
    '$2a$11$8K1p/a0dL3LkW3lKJCJHqOz7xHnHDCvV6FVhKvBvGqLYJlJe.hkHS',
    'System',
    'Administrator',
    true,
    true,
    CURRENT_TIMESTAMP
)
ON CONFLICT (username) DO NOTHING;

-- Assign super_admin role to default admin user
INSERT INTO user_roles (user_id, role_id)
VALUES (
    '00000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000001'
)
ON CONFLICT DO NOTHING;

