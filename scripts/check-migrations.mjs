import { createHash } from 'node:crypto'
import { readFile, readdir } from 'node:fs/promises'

const manifest = JSON.parse(await readFile(new URL('../supabase/migration-manifest.json', import.meta.url), 'utf8'))
const directory = new URL('../supabase/migrations/', import.meta.url)
if (manifest.formatVersion !== 1 || !Array.isArray(manifest.entries)) throw new Error('Unsupported migration manifest format.')
const actual = (await readdir(directory)).filter(name => name.endsWith('.sql')).sort()
const expected = manifest.entries.map(entry => entry.file).sort()
if (JSON.stringify(actual) !== JSON.stringify(expected)) throw new Error('Migration folder and manifest do not match.')
let previousVersion = ''
for (let index = 0; index < manifest.entries.length; index += 1) {
  const entry = manifest.entries[index]
  if (entry.sequence !== index + 1) throw new Error('Migration sequence gap at ' + entry.file)
  if (!/^\d{14}$/.test(entry.version) || (previousVersion && entry.version <= previousVersion)) throw new Error('Migration versions must be unique, increasing 14-digit timestamps.')
  if (entry.file !== String(index + 1).padStart(3, '0') + '_Tikora_Characters_Core.sql') throw new Error('Unexpected migration filename: ' + entry.file)
  const contents = await readFile(new URL('../supabase/migrations/' + entry.file, import.meta.url))
  const header = Buffer.from('blob ' + contents.length + '\0')
  const actualHash = createHash('sha1').update(Buffer.concat([header, contents])).digest('hex')
  if (actualHash !== entry.gitBlobSha1) throw new Error('Migration Git blob hash mismatch: ' + entry.file)
  previousVersion = entry.version
}
console.log('Verified ' + manifest.entries.length + ' migration(s), sequence, timestamp order, and Git blob provenance.')
