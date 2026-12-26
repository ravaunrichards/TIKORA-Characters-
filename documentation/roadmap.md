# TIKORA Characters — Implementation Roadmap

A phase is complete only when deliverables are implemented, tested, reviewed, and supported by evidence. Do not advance past a blocked phase.

| Phase | Scope | Exit evidence |
|---|---|---|
| 01 | Repository foundation and architecture | Docs, conventions, verified project baseline |
| 02 | Database, migrations, and storage | Reviewed migrations, RLS and storage policy tests |
| 03 | Registry and universal profiles | CRUD, validation, ownership tests |
| 04 | Categories, taxonomy, search, collections | Taxonomy management and search tests |
| 05 | Character Studio and creation tools | Usable creation/edit flows and E2E tests |
| 06 | 2D/3D asset management | Secure upload, validation, previews, versioning |
| 07 | Animation, expressions, poses, movement | Supported formats and playback/metadata tests |
| 08 | Voice, dialogue, AI character configuration | Consent, safety, provider abstraction, tests |
| 09 | Licensing, permissions, moderation, audit | Policy enforcement and security evidence |
| 10 | TIKORA-wide product integrations | Contract tests for each enabled integration |
| 11 | Standalone/integrated release synchronization | Shared-source and deployment compatibility checks |
| 12 | Full QA, CI/CD, deployment, production verification | Passing CI, health checks, smoke and rollback evidence |

## Phase 02 progress\n\n- [x] Inspect the existing TIKORA Supabase project, current migration history, tables, and Storage buckets.\n- [x] Define eight isolated character-library tables with explicit foreign keys and indexes.\n- [x] Enable RLS on all eight tables and define least-privilege access policies.\n- [x] Define private character asset bucket, canonical owner/character/asset paths, and upload policies.\n- [x] Add migration manifest integrity and static schema-security checks to CI.
- [x] Add a TIKORA-style isolated migration materializer so clean repository filenames are timestamped only in a temporary CLI workdir.\n- [x] Document the owner/viewer/outsider and Storage security test matrix.\n- [ ] Verify the GitHub Actions run.\n- [ ] Replay the migration on an isolated local/preview database and run live RLS/Storage tests.\n- [ ] Port through the parent TIKORA migration manifest and controlled release pipeline.\n\nPhase 02 is **in progress** until CI and isolated database verification pass. No production DDL has been applied.\n\n## Phase 01 checklist

- [x] Confirm an existing TIKORA Characters repository is available.
- [x] Establish repository mission and architecture principles.
- [x] Add a safe environment template.
- [x] Document architecture and integration boundaries.
- [x] Document gated implementation phases.
- [x] Inspect the main TIKORA repository and verify React, TypeScript, Vite, and Node.js baseline.
- [x] Inspect Supabase configuration and document migration-history safeguards.
- [x] Add the initial React/Vite application shell and build/typecheck CI workflow.
- [ ] Verify the first GitHub Actions run; no passing CI result is claimed yet.
- [ ] Confirm the exact storage policies and integration contracts before implementing database changes.

## Operating rules

1. Never claim a phase complete based on documentation alone.
2. Never overwrite existing migrations or credentials.
3. Never deploy while required CI checks fail.
4. Keep a record of blockers, decisions, and verification results.
5. Preserve existing working TIKORA functionality.
