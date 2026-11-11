# Soft Tennis backend

## Local setup

Use Node.js 22 or newer. Copy `.env.example` to `.env`, then set:

- `DATABASE_URL` to a PostgreSQL connection string.
- `JWT_ACCESS_SECRET` and `JWT_REFRESH_SECRET` to different random values of at least 32 characters.
- `PORT` (defaults to `3001`).
- `CORS_ORIGINS` to a comma-separated allowlist of web origins.

Generate secret values locally with Node.js, and keep them only in the ignored
`.env` file or a secret manager:

```powershell
node -e "console.log(require('node:crypto').randomBytes(48).toString('base64url'))"
```

Install dependencies and generate the Prisma client without changing the
database:

```powershell
npm ci
npx prisma generate
npm run start:dev
```

The API listens on `/health` for a process-health check. Public registration
always creates a `USER`; elevated roles must be provisioned by an administrator.
JWT role permissions are loaded from PostgreSQL on each authenticated request.
The login attempt limit is per process and keyed by client IP plus normalized
email; use shared rate-limit storage before running multiple API instances.

## Database changes

Do not run `prisma migrate`, `db push`, seed, or bootstrap commands without the
separate migration/seed approval required by the implementation plan. The
development backend can be built and tested without applying a migration.

## Verification

```powershell
npm run build
npm test -- --runInBand
npm run test:e2e -- --runInBand
```

The e2e suite overrides Prisma with test doubles and does not write to the
configured database.
