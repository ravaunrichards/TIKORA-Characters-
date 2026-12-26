import { createHash } from 'node:crypto'
import { mkdir, readFile, rename, rm, writeFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = dirname(dirname(fileURLToPath(import.meta.url)))
const migrationsDir = join(root, 'supabase', 'migrations')
const manifestPath = join(root, 'supabase', 'migration-manifest.json')
const args = process.argv.slice(2)
const nameIndex = args.indexOf('--name')
if (nameIndex < 0 || !args[nameIndex + 1]) {
  throw new Error('Usage: npm run migration:new -- --name descriptive_feature')
}
const words = args[nameIndex + 1].toLowerCase().match(/[a-z0-9]+/g) ?? []
if (!words.length) throw new Error('Migration name must contain letters or numbers.')
const acronyms = { api: 'API', rbac: 'RBAC', rls: 'RLS', rpc: 'RPC', url: 'URL', id: 'ID', ui: 'UI', ux: 'UX', sql: 'SQL', jwt: 'JWT', tikora: 'Tikora' }
const title = words.map(word => acronyms[word] ?? word[0].toUpperCase() + word.slice(1)).join('_')
const manifest = JSON.parse(await readFile(manifestPath, 'utf8'))
if (manifest.formatVersion !== 1 || !Array.isArray(manifest.entries)) throw new Error('Unsupported migration manifest.')
const sequence = manifest.entries.length + 1
const file = String(sequence).padStart(3, '0') + '_' + title + '.sql'
if (manifest.entries.some(entry => entry.file.toLowerCase() === file.toLowerCase())) throw new Error('Migration filename already exists: ' + file)
const previous = manifest.entries.at(-1)?.version ?? '19700101000000'
const previousDate = new Date(Date.UTC(
  Number(previous.slice(0, 4)), Number(previous.slice(4, 6)) - 1, Number(previous.slice(6, 8)),
  Number(previous.slice(8, 10)), Number(previous.slice(10, 12)), Number(previous.slice(12, 14)),
))
const version = new Date(Math.max(Date.now(), previousDate.getTime() + 1000)).toISOString().replace(/[-:TZ.]/g, '').slice(0, 14)
const contents = '-- TIKORA Characters migration ' + String(sequence).padStart(3, '0') + ': ' + title.replaceAll('_', ' ') + '\n-- Supabase version: ' + version + '\n\n'
const bytes = Buffer.from(contents, 'utf8')
const blobHeader = Buffer.from('blob ' + bytes.length + '\0')
const gitBlobSha1 = createHash('sha1').update(Buffer.concat([blobHeader, bytes])).digest('hex')
const filePath = join(migrationsDir, file)
const tempManifestPath = manifestPath + '.tmp'
await mkdir(migrationsDir, { recursive: true })
await writeFile(filePath, contents, { flag: 'wx' })
try {
  const next = { ...manifest, entries: [...manifest.entries, { sequence, version, file, gitBlobSha1 }] }
  await writeFile(tempManifestPath, JSON.stringify(next, null, 2) + '\n', 'utf8')
  await rename(tempManifestPath, manifestPath)
} catch (error) {
  await rm(filePath, { force: true })
  await rm(tempManifestPath, { force: true })
  throw error
}
console.log('Created ' + file + ' with Supabase version ' + version)
console.log('Edit the SQL, then run npm run check:migrations before testing it locally.')
