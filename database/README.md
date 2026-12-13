# Ghose Cloud - Database

This directory contains the database schema, migrations, and documentation for **Ghose Cloud**.

Ghose Cloud uses PostgreSQL as its primary relational database for managing users, organisations, teams, projects, compute instances, API keys, and infrastructure operations.

## Technology Stack

- **Database:** PostgreSQL 18+
- **Database Driver:** pgx v5
- **Backend:** Go
- **Timestamp Standard:** UTC
- **Primary Key Strategy:** UUID

## Directory Structure

```text
database/
├── README.md
└── schema.sql
```

The directory will be extended with versioned migration files as the migration system is implemented.

## Database Architecture

The current schema contains 11 tables organised around identity, organisation management, and infrastructure management.

| Table | Description |
|---|---|
| `users` | Stores user account information. |
| `users_profile` | Stores user profile details. |
| `users_credentials` | Stores authentication credentials and password hashes. |
| `organizations` | Stores organisation information. |
| `organization_members` | Defines organisation membership and roles. |
| `teams` | Stores teams belonging to organisations. |
| `team_members` | Defines team membership. |
| `projects` | Stores projects belonging to organisations and optionally teams. |
| `instances` | Stores compute instance metadata. |
| `api_keys` | Stores API key metadata and hashed keys. |
| `operations` | Tracks compute instance operations and their statuses. |

## Database Relationships

- A user can belong to multiple organisations.
- An organisation can have multiple members and teams.
- A team belongs to one organisation.
- Team members must belong to the corresponding organisation.
- Projects belong to an organisation and can optionally be assigned to a team.
- Projects can contain multiple compute instances.
- Compute operations are associated with instances.
- API keys belong to users.

Foreign keys, unique constraints, check constraints, and indexes enforce important data-integrity rules.

## PostgreSQL Configuration

### Database Details

| Property | Value |
|---|---|
| Database name | `ghose_cloud` |
| Default port | `5432` |
| Encoding | UTF8 |
| Timezone | UTC |
| Application role | `ghose_cloud_app` |

### Create the Database

```bash
sudo -u postgres createdb ghose_cloud
```

If the database already exists, do not run this command again.

### Apply the Initial Schema

```bash
sudo -u postgres psql \
  -d ghose_cloud \
  -f database/schema.sql
```

The schema should only be applied to a fresh database. For existing databases, use versioned migrations to manage subsequent changes.

### Verify the Database

Connect to PostgreSQL:

```bash
sudo -u postgres psql -d ghose_cloud
```

Check the timezone:

```sql
SHOW timezone;
```

List the tables:

```sql
\dt
```

## Environment Variables

The Go backend reads its database configuration from environment variables.

| Variable | Description | Default |
|---|---|---|
| `DATABASE_HOST` | PostgreSQL host | Required |
| `DATABASE_PORT` | PostgreSQL port | `5432` |
| `DATABASE_USER` | Database username | Required |
| `DATABASE_PASSWORD` | Database password | Required |
| `DATABASE_NAME` | Database name | Required |
| `DATABASE_SSLMODE` | PostgreSQL SSL mode | `disable` |
| `DATABASE_MAX_CONNS` | Maximum pool connections | `10` |
| `DATABASE_MIN_CONNS` | Minimum pool connections | `2` |

Example local configuration:

```dotenv
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_USER=ghose_cloud_app
DATABASE_PASSWORD=your_password
DATABASE_NAME=ghose_cloud
DATABASE_SSLMODE=disable
DATABASE_MAX_CONNS=10
DATABASE_MIN_CONNS=2
```

**Security:** Never commit `.env` files or database passwords to version control. Use `.env.example` as a template.

## UTC Timestamp Convention

Ghose Cloud uses UTC as its canonical timestamp standard.

- All timestamp columns use PostgreSQL `TIMESTAMPTZ`.
- Backend-generated timestamps use Go's `time.Now().UTC()`.
- Database sessions are configured to use UTC.
- API timestamps are returned in RFC3339 format.
- The frontend converts UTC timestamps into the user's local timezone for display.

Example API timestamp:

```text
2026-12-14T08:30:00Z
```

## Database Connection

The Go backend uses `github.com/jackc/pgx/v5/pgxpool` for PostgreSQL connectivity and connection pooling.

The database connection implementation is located at:

```text
backend/internal/database/postgres.go
```

It provides:

- Environment-based database configuration.
- PostgreSQL connection pooling.
- Configurable connection limits.
- Connection timeout handling.
- Database connectivity verification using `Ping()`.

## Database Migrations

Versioned database migrations will be introduced using `golang-migrate`.

Planned structure:

```text
backend/migrations/
├── 000001_initial_schema.up.sql
└── 000001_initial_schema.down.sql
```

Migrations will provide:

- Version-controlled schema changes.
- Reproducible database setup.
- Upgrade and rollback support.
- Consistent database structure across environments.

## Development Guidelines

1. All schema changes must be version-controlled.
2. Avoid modifying production databases manually.
3. Use migrations for schema updates.
4. Preserve referential integrity through foreign keys.
5. Use UUIDs for entity identifiers.
6. Store timestamps in UTC.
7. Never store plaintext passwords or API keys.
8. Keep database credentials outside source control.
9. Use transactions when performing related multi-table operations.
10. Keep application database permissions separate from administrative permissions.

## Current Implementation Status

- [x] Initial PostgreSQL schema
- [x] User and profile tables
- [x] Organisation and team management tables
- [x] Project and compute instance tables
- [x] API key and operation tables
- [x] Primary keys, foreign keys, constraints, and indexes
- [x] UTC timestamp configuration
- [x] Dedicated application database role
- [x] Go PostgreSQL connection using pgxpool
- [ ] Versioned database migrations
- [ ] Automated schema constraint tests
- [ ] API database health check

---

**Ghose Cloud: ** Local cloud infrastructure management platform.