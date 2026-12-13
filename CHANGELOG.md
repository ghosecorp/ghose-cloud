# Changelog - Ghose Cloud

All notable changes to the Ghose Cloud platform will be documented in this file.

This changelog tracks changes across the entire project, including backend, frontend, database, infrastructure, APIs, security, and documentation.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Planned
- Complete PostgreSQL database integration.
- Implement versioned database migrations.
- Add database health monitoring.
- Implement automated database constraint tests.
- Develop user registration and authentication.
- Build the initial REST API.
- Introduce compute instance management through Docker.
- Develop the initial management dashboard.

## [0.1.0] - 2026-12-14

### Added
- Established the initial Ghose Cloud project structure.
- Created the initial PostgreSQL database schema.
- Added user account, profile, and credential management tables.
- Added organisation and team management tables.
- Added project and compute instance tables.
- Added API key and infrastructure operation tables.
- Defined database relationships, constraints, and indexes.
- Added automatic `updated_at` timestamp triggers.
- Established UTC as the database timestamp standard.
- Created a dedicated PostgreSQL application role.
- Integrated PostgreSQL connectivity into the Go backend using `pgxpool`.
- Added environment-based database configuration.
- Verified successful Go application connectivity to PostgreSQL.
- Added initial database documentation.

### Security
- Separated application database credentials from administrative credentials.
- Restricted application database permissions.
- Established password-hashing and API-key-hashing requirements.

---

## Change Categories

Changes should be grouped under the following categories:

- **Added** - New features and capabilities.
- **Changed** - Changes to existing functionality.
- **Deprecated** - Features scheduled for removal.
- **Removed** - Removed functionality.
- **Fixed** - Bug fixes and corrections.
- **Security** - Security improvements and vulnerability fixes.

## Versioning Guidelines

Ghose Cloud follows Semantic Versioning:

`MAJOR.MINOR.PATCH`

- **MAJOR:** Breaking changes to APIs, architecture, or functionality.
- **MINOR:** New backward-compatible features.
- **PATCH:** Backward-compatible bug fixes and improvements.

## Contribution Guidelines

1. Update this changelog when introducing significant project changes.
2. Group changes under the appropriate category.
3. Keep unreleased changes under `[Unreleased]`.
4. Document breaking changes clearly.
5. Include the release date when publishing a version.
6. Keep entries concise and understandable.

---

**Ghose Cloud** - Local cloud infrastructure management platform.