# Verified TIKORA Platform Baseline

**Source inspected:** `ravaunrichards/Tikora`, default branch `main`.
**Purpose:** Record the platform conventions used to initialize TIKORA Characters. Recheck these values before dependency upgrades or integration work.

## Frontend baseline

- React 19.3.1 and React DOM 19.3.1.
- TypeScript 7.1.2.
- Vite 8.4.5.
- Node.js 24 or later.
- ES modules, strict TypeScript, and the React JSX transform.
- Supabase JavaScript client 2.121.0 is included for later integration work; no live client connection is configured in this initial shell.

The Characters repository uses these versions as an initial compatibility baseline, not as a guarantee that all application modules or deployment environments have already been tested.

## Backend and infrastructure boundaries

The main TIKORA repository uses Supabase configuration, PostgreSQL migrations, Edge Functions, and a LiveKit room adapter. TIKORA Characters must integrate through documented, authenticated contracts and reuse existing platform infrastructure where approved.

Do not create a second production Supabase project, authentication system, or LiveKit project for this feature without an explicit architecture decision.

## Migration safety

The inspected TIKORA maintenance documentation records historical differences between repository migration files and hosted Supabase migration history, including intentionally pending migrations. The Characters project must not run `supabase db push`, reset production, delete migration records, or modify the parent project's migration history as part of its initialization.

Before adding any shared-database migration:
1. Reinspect the current main TIKORA migration manifest and production reconciliation status.
2. Confirm whether Characters tables belong in the existing project and agree on a collision-free migration naming convention.
3. Review RLS, storage policies, ownership, and rollback behavior.
4. Use a disposable local/preview database for replay and tests.
5. Obtain the normal release approval before any hosted migration.

## Current Characters repository state

The initial React/Vite application shell and a GitHub Actions workflow for type-checking and production builds have been committed. The first workflow run has not yet been verified. A package lockfile is not yet committed; the workflow currently uses npm install until a reproducible lockfile is generated and checked in.
