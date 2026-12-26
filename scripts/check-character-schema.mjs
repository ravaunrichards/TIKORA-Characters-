import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'

const sql = await readFile(new URL('../supabase/migrations/001_Tikora_Characters_Core.sql', import.meta.url), 'utf8')
const expectedTables = [
  'tikora_character_categories',
  'tikora_characters',
  'tikora_character_licenses',
  'tikora_character_permissions',
  'tikora_character_assets',
  'tikora_character_versions',
  'tikora_character_collections',
  'tikora_character_collection_items',
]
for (const table of expectedTables) {
  assert.match(sql, new RegExp('create table public\.' + table + '\s*\(', 'i'), 'Missing table: ' + table)
  assert.match(sql, new RegExp('alter table public\.' + table + ' enable row level security', 'i'), 'RLS is not enabled: ' + table)
}
assert.match(sql, /revoke all on[\s\S]*?from anon, public/i, 'Anonymous and PUBLIC grants must be revoked.')
assert.match(sql, /grant all on[\s\S]*?to service_role/i, 'The trusted TIKORA backend role needs explicit table privileges.')
assert.match(sql, /grant select, insert, update, delete[\s\S]*?to authenticated/i, 'Authenticated privileges must be explicit and RLS-protected.')
assert.match(sql, /insert into storage\.buckets[\s\S]*?'tikora-characters'[\s\S]*?false/i, 'Character bucket must be created as private.')
assert.match(sql, /create policy[\s\S]*?on storage\.objects/i, 'Storage RLS policies are required.')
assert.match(sql, /storage\.foldername\(name\)\)\[1\]/i, 'Storage paths must be scoped to the authenticated owner folder.')
assert.match(sql, /processing_status = 'pending'/i, 'Uploads must require a pending asset registry record.')
assert.match(sql, /references public\\.tikora_characters\\(id, owner_id\\) on delete restrict/i, 'Character deletion must be blocked while asset records remain.')
assert.match(sql, /split_part\\(storage_path, '\/', 3\\) = id::text/i, 'Asset paths must be bound to the asset record ID.')
assert.match(sql, /status = 'draft' and visibility = 'private'/i, 'Direct client character creation must remain private draft-only.')
assert.match(sql, /review_status = 'pending'/i, 'User-submitted license claims must remain pending review.')
assert.doesNotMatch(sql, /security\s+definer/i, 'Do not add SECURITY DEFINER functions to this initial migration.')
assert.doesNotMatch(sql, /auth\.role\s*\(/i, 'Use explicit policy role clauses, not deprecated auth.role().')
assert.doesNotMatch(sql, /update storage\.buckets/i, 'Do not mutate existing storage bucket settings.')
console.log('Character schema security checks passed for ' + expectedTables.length + ' tables.')
