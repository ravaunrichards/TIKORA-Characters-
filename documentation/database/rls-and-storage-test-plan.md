# Character RLS and Storage Test Plan

Run these tests against a disposable local Supabase stack or an isolated preview branch after migration replay. Never use production users or production data for policy tests.

| Scenario | Expected result |
|---|---|
| Signed-in owner creates a character | Allowed only as a private draft |
| User attempts to create a character for another owner | Denied |
| User attempts to publish directly through the client | Denied |
| Owner reads own draft | Allowed |
| Different user reads private draft | Denied unless an explicit viewer grant exists |
| Viewer reads granted character | Allowed |
| Viewer edits character or uploads its assets | Denied in this phase |
| Signed-in user reads published/public character | Allowed |
| Anonymous user queries character tables | Denied |
| Owner registers asset with pending status and matching path | Allowed |
| Upload path owner segment differs from auth.uid() | Denied |
| Upload path character segment differs from registered character | Denied |
| Asset has no matching pending registry row | Denied |
| Unregistered object path is listed/read | Denied |
| Private asset is requested by an unrelated user | Denied |
| User attempts to mark license verified or self-approve commercial use | Denied |
| User accesses another owner's collection or collection item | Denied |
| Service-role backend performs reviewed processing | Allowed server-side only |

## Verification sequence

1. Run `npm run check:migrations` and `npm run check:characters-schema`.
2. Start an isolated local Supabase stack with the current supported CLI.
3. Apply the migration locally and inspect all eight table definitions, indexes, foreign keys, grants, and RLS policies.
4. Create two disposable Auth users and run the owner/grantee/outsider scenarios with their JWTs.
5. Test Storage upload, listing, signed URL generation, replacement, and deletion with valid and invalid paths.
6. Run Supabase security and performance advisors and review every finding introduced by this migration.
7. Record test output before porting the migration into the parent TIKORA migration manifest.

The repository has not yet run this integration test suite; a committed test plan is not evidence of a passing database test.
