# Security, Licensing, and Permissions

## Asset provenance

Every imported or created character asset must have a recorded source and rights basis. Record creator, source URL or internal origin, acquisition date, license, attribution requirements, allowed uses, restrictions, and supporting evidence where available.

Do not assume a publicly downloadable asset is free to reuse. Do not redistribute proprietary game assets, extracted models, copyrighted characters, music, voices, or textures without appropriate permission.

## Character ownership and consent

- Distinguish character creator, owner, editor, and viewer roles.
- Record consent and authorization for realistic likenesses and voice replicas.
- Provide takedown, correction, and revocation workflows.
- Do not present generated or fictional characters as real people.
- Respect age, privacy, and platform safety requirements.

## Access control

- Enforce authorization on the server and in database policies.
- Use Supabase RLS for user-scoped records.
- Keep service-role keys and internal secrets server-side.
- Validate storage paths and signed URL lifetimes.
- Limit file size, MIME types, and supported formats.
- Scan and process untrusted uploads in isolated services.
- Log privileged changes and permission grants/revocations.

## Licensing metadata

A license record should include identifier, license name/version, rights holder, permitted use, prohibited use, attribution text, territory/duration if relevant, and evidence/reference. Unknown rights must remain explicitly unresolved and block distribution until reviewed.

## Security review gates

Before production, test horizontal and vertical access control, private asset URL leakage and expiry, upload validation and malicious file handling, API authentication and rate limits, audit events, secret scanning, and dependency checks in CI.
