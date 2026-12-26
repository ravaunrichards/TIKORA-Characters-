# TIKORA Characters

A centralized, TIKORA-wide character library for creating, organizing, storing, governing, and reusing character identities and authorized assets across TIKORA.

## Mission

Support all character types: realistic human, cartoon, anime, 2D illustration, 3D, game, fantasy, superhero, animal, historical, fictional, and AI-generated characters.

This is a shared platform capability, not a collection of separate character databases owned by individual TIKORA features.

## Architecture principles

- One canonical character registry and asset identity model.
- Reuse existing TIKORA authentication, Supabase project, storage, backend, and deployment infrastructure where verified and appropriate.
- Do not create duplicate credentials, identity systems, databases, or LiveKit projects.
- Keep standalone development and TIKORA integration aligned through one shared source of truth and controlled releases.
- Enforce ownership, licensing, consent, visibility, and access permissions for every character and asset.
- Keep third-party and user-supplied assets traceable to their source and usage rights.
- Preserve existing TIKORA features and migration history.

## Planned capabilities

- Universal character profiles, metadata, search, categories, tags, collections, and templates.
- 2D images, illustrations, thumbnails, sprites, 3D models, materials, and textures.
- Expressions, poses, movement, animation metadata, voice profiles, dialogue, and AI-character configuration.
- Character Studio, asset versioning, attribution, licensing, permissions, moderation, and TIKORA-wide integrations.

## Repository layout

- apps/: standalone, integrated, and admin application entry points.
- src/core/: registry, domain logic, asset and permission services.
- src/categories/: character category definitions and adapters.
- src/studio/: character creation and editing modules.
- src/library/: search, collections, templates, and asset access.
- src/integrations/: TIKORA product adapters.
- src/api/, src/services/, src/shared/, src/security/: application contracts and shared services.
- database/: Supabase migrations, schemas, policies, and seeds.
- storage/: storage conventions and asset manifests, not binary uploads.
- documentation/: architecture, API, database, security, and operations docs.
- tests/: unit, integration, security, performance, and end-to-end tests.

## Infrastructure policy

Inspect the existing TIKORA codebase and deployment configuration before selecting framework versions, environment variable names, migration conventions, or service URLs. Never commit real secrets. Use server-side secret handling and least-privilege access.

## Development status

The repository foundation and architecture documentation are being established first. A phase is not complete until implementation, tests, and verification evidence exist. See documentation/architecture/overview.md, documentation/roadmap.md, and documentation/security/licensing-and-permissions.md.

## Contribution workflow

1. Work on a focused feature branch.
2. Keep changes scoped and documented.
3. Add or update tests with implementation.
4. Validate migrations and integration compatibility.
5. Open a pull request and require CI checks before merging.
6. Deploy only after successful checks and environment verification.
