# Character Database and Storage Contract

## Database target

The canonical target is the existing TIKORA Supabase project, **Tikora**. The separate GameWave project is not used for this TIKORA-wide library. This repository commit does not apply hosted DDL.

The initial migration creates eight isolated `tikora_character_*` tables:
- Categories and the universal character registry.
- Character licenses and viewer permission grants.
- Asset metadata and immutable character snapshots.
- User-owned collections and collection membership.

Every new table has RLS enabled. Anonymous and PUBLIC table privileges are revoked. Authenticated users receive only the privileges needed by the policies; the existing TIKORA backend's service role receives server-side access. Categories are read-only to application users.

## Ownership and visibility

- Every character is owned by a TIKORA Auth user through `auth.users(id)`.
- New characters are private drafts by default.
- Direct client writes are restricted to private drafts; publication requires a later reviewed server-side workflow.
- Public character and public asset reads require an authenticated TIKORA session and a published/public parent character.
- Unlisted characters are not included in public discovery.
- Viewer grants allow a grantee to read a character and related metadata. Collaborator editing and asset uploads are intentionally not enabled in this phase.
- Collections are owner-only and can contain only characters owned by the collection owner.
- Version snapshots are append-only for application users; owner-only inserts are allowed.
- License records remain pending and cannot self-assert verification or commercial/redistribution rights. A later trusted review workflow must set verified status.

## Asset storage

A dedicated `tikora-characters` Storage bucket is created as **private**, with a 100 MiB per-object limit and an allowlist of common image, glTF, audio, and video MIME types.

Canonical object path:

```text
{owner_user_uuid}/{character_uuid}/{asset_uuid}/{filename}
```

Create the asset metadata row before uploading the object. Storage RLS checks that the first path segment is the authenticated owner, the second segment matches the character ID in the registered asset row, and the row is in the pending upload state. The bucket is private; clients must request a signed URL only after the application has authorized access. To delete a character that has assets, delete the Storage objects first, then their asset registry rows, then the character record. The database restricts character deletion while asset rows remain so object references are not orphaned.

The migration does not change existing `tikora-media`, `tikora-audio`, `tikora-replays`, profile, or verification buckets or their policies.

## Migration control

This repository uses clean `NNN_Title.sql` filenames plus a manifest containing the native 14-digit Supabase migration version and Git blob hash. The migration timestamp is later than the latest TIKORA production migration observed during inspection.

Before production release, port the migration into the parent TIKORA repository using its own migration creation workflow and manifest/materialization bridge. Reconcile the production migration history, test on a disposable or preview database, run security advisors and RLS tests, and release through the existing backend-controlled pipeline. Do not run `supabase db push`, reset production, delete migration records, or apply this file directly from this standalone repository.

## Follow-up work

- Automated database tests for owner, grantee, public, and unauthorized access paths.
- Secure upload orchestration, MIME sniffing, malware/content validation, and server-side processing.
- Trusted license review and publication workflow.
- Collaborator editor permissions after a reviewed update-policy design.
- Additional model formats only after a safe conversion/preview pipeline is selected.
