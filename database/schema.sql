
-- =====================================================
-- GHOSE CLOUD
-- Multi-tenant cloud infrastructure platform
-- PostgreSQL 18+
-- Time standard: UTC
-- =====================================================

-- =====================================================
-- DATABASE TIMEZONE
-- =====================================================

SET TIME ZONE 'UTC';

-- =====================================================
-- 1. USERS
-- Core user identity
-- =====================================================

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'suspended', 'deleted')),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 2. USERS PROFILE
-- Personal information
-- =====================================================

CREATE TABLE users_profile (
    user_id UUID PRIMARY KEY REFERENCES users(id)
        ON DELETE CASCADE,

    first_name VARCHAR(100),
    last_name VARCHAR(100),
    display_name VARCHAR(150),
    avatar_url TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 3. USERS CREDENTIALS
-- Authentication information
-- =====================================================

CREATE TABLE users_credentials (
    user_id UUID PRIMARY KEY REFERENCES users(id)
        ON DELETE CASCADE,

    email VARCHAR(255) NOT NULL,
    password_hash TEXT,

    email_verified_at TIMESTAMPTZ,
    password_updated_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_users_credentials_email
    ON users_credentials (LOWER(email));

-- =====================================================
-- 4. ORGANIZATIONS
-- Independent cloud tenants
-- =====================================================

CREATE TABLE organizations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    name VARCHAR(150) NOT NULL,
    slug VARCHAR(100) NOT NULL UNIQUE,

    created_by UUID NOT NULL REFERENCES users(id),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 5. ORGANIZATION MEMBERS
-- User membership and organization-level roles
-- =====================================================

CREATE TABLE organization_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    organization_id UUID NOT NULL
        REFERENCES organizations(id) ON DELETE CASCADE,

    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,

    role VARCHAR(30) NOT NULL DEFAULT 'member'
        CHECK (role IN (
            'owner',
            'admin',
            'member',
            'billing'
        )),

    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (organization_id, user_id),

    UNIQUE (organization_id, user_id, id)
);

-- =====================================================
-- 6. TEAMS
-- Teams within organizations
-- =====================================================

CREATE TABLE teams (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    organization_id UUID NOT NULL
        REFERENCES organizations(id) ON DELETE CASCADE,

    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (organization_id, slug),

    UNIQUE (id, organization_id)
);

-- =====================================================
-- 7. TEAM MEMBERS
-- Team membership and team-level roles
-- =====================================================

CREATE TABLE team_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    team_id UUID NOT NULL,
    organization_id UUID NOT NULL,
    user_id UUID NOT NULL,

    role VARCHAR(20) NOT NULL DEFAULT 'member'
        CHECK (role IN ('lead', 'member')),

    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (team_id, user_id),

    FOREIGN KEY (team_id, organization_id)
        REFERENCES teams(id, organization_id)
        ON DELETE CASCADE,

    FOREIGN KEY (organization_id, user_id)
        REFERENCES organization_members(organization_id, user_id)
        ON DELETE CASCADE
);

-- =====================================================
-- 8. PROJECTS
-- Organization-owned resource groups
-- =====================================================

CREATE TABLE projects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    organization_id UUID NOT NULL,
    team_id UUID,

    name VARCHAR(100) NOT NULL,
    description TEXT,

    created_by UUID NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (organization_id, name),

    FOREIGN KEY (organization_id, created_by)
        REFERENCES organization_members(organization_id, user_id),

    FOREIGN KEY (team_id, organization_id)
        REFERENCES teams(id, organization_id)
);

-- =====================================================
-- 9. COMPUTE INSTANCES
-- Container-based compute resources
-- =====================================================

CREATE TABLE instances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    project_id UUID NOT NULL
        REFERENCES projects(id) ON DELETE CASCADE,

    name VARCHAR(100) NOT NULL,
    image VARCHAR(255) NOT NULL,

    cpu_cores NUMERIC(4,2) NOT NULL DEFAULT 0.50,
    memory_mb INTEGER NOT NULL DEFAULT 512,

    container_id VARCHAR(255) UNIQUE,
    host_port INTEGER,

    status VARCHAR(20) NOT NULL DEFAULT 'provisioning'
        CHECK (status IN (
            'provisioning',
            'running',
            'stopped',
            'failed',
            'deleting'
        )),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (project_id, name),

    CHECK (cpu_cores > 0),
    CHECK (memory_mb > 0),
    CHECK (
        host_port IS NULL OR
        host_port BETWEEN 1 AND 65535
    )
);

-- =====================================================
-- 10. API KEYS
-- User API authentication
-- =====================================================

CREATE TABLE api_keys (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,

    name VARCHAR(100) NOT NULL,
    key_prefix VARCHAR(12) NOT NULL,
    key_hash CHAR(64) NOT NULL UNIQUE,

    last_used_at TIMESTAMPTZ,
    expires_at TIMESTAMPTZ,
    revoked_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 11. OPERATIONS
-- Infrastructure lifecycle operations
-- =====================================================

CREATE TABLE operations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    instance_id UUID REFERENCES instances(id)
        ON DELETE SET NULL,

    instance_name VARCHAR(100),

    operation_type VARCHAR(20) NOT NULL
        CHECK (operation_type IN (
            'create',
            'start',
            'stop',
            'restart',
            'delete'
        )),

    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN (
            'pending',
            'running',
            'succeeded',
            'failed'
        )),

    error_message TEXT,

    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- INDEXES
-- =====================================================

CREATE INDEX idx_org_members_user
    ON organization_members(user_id);

CREATE INDEX idx_team_members_user
    ON team_members(user_id);

CREATE INDEX idx_teams_organization
    ON teams(organization_id);

CREATE INDEX idx_projects_organization
    ON projects(organization_id);

CREATE INDEX idx_projects_team
    ON projects(team_id);

CREATE INDEX idx_instances_project
    ON instances(project_id);

CREATE INDEX idx_instances_status
    ON instances(status);

CREATE INDEX idx_api_keys_user
    ON api_keys(user_id);

CREATE INDEX idx_operations_instance
    ON operations(instance_id);

CREATE INDEX idx_operations_status
    ON operations(status);

-- =====================================================
-- UPDATED_AT TRIGGER FUNCTION
-- =====================================================

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- TRIGGERS
-- =====================================================

CREATE TRIGGER users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER users_profile_updated_at
BEFORE UPDATE ON users_profile
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER users_credentials_updated_at
BEFORE UPDATE ON users_credentials
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER organizations_updated_at
BEFORE UPDATE ON organizations
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER projects_updated_at
BEFORE UPDATE ON projects
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER instances_updated_at
BEFORE UPDATE ON instances
FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- =====================================================
-- END OF GHOSE CLOUD SCHEMA
-- =====================================================
