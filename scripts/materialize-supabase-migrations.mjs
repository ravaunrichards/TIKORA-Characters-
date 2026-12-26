import { createHash } from 'node:crypto'
import { cp, mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises'
import { relative, resolve, dirname, join, sep } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = dirname(dirname(fileURLToPath(import.meta.url)))
const args = process.argv.slice(2)
const outIndex = args.indexOf('--out')
if (outIndex < 0 || !args[outIndex + 1]) {
  throw new Error('Usage: npm run migration:materialize -- --out <temporary-directory-outside-repository>')
}
const output = resolve(args[outIndex + 1])
const rel = relative(root, output)
if (rel === '' || (rel !== '..' && !rel.startsWith('..' + sep))) {
  throw new Error('The staging directory must be outside the Git repository.')
}

const supabaseRoot = join(root, 'supabase')
const manifest = JSON.parse(await readFile(join(supabaseRoot, 'migration-manifest.json'), 'utf8'))
if (manifest.formatVersion !== 1 || !Array.isArray(manifest.entries)) throw new Error('Unsupported migration manifest.')
const sourceDirectory = join(supabaseRoot, 'migrations')
const sourceFiles = (await readdir(sourceDirectory)).filter(name => name.endsWith('.sql')).sort()
const expectedFiles = manifest.entries.map(entry => entry.file).sort()
if (JSON.stringify(sourceFiles) !== JSON.stringify(expectedFiles)) throw new Error('Migration folder and manifest differ.')

await rm(output, { recursive: true, force: true })
await mkdir(join(output, 'supabase', 'migrations'), { recursive: true })
await cp(supabaseRoot, join(output, 'supabase'), {
  recursive: true,
  filter(source) {
    const path = relative(supabaseRoot, source)
    return path !== 'migrations' && !path.startsWith('migrations' + sep) && path !== 'migration-manifest.json'
  },
})

const stagedConfigPath = join(output, 'supabase', 'config.toml')
let config = await readFile(stagedConfigPath, 'utf8')
const section = /^\[db\.migrations\]\s*$/m
if (!section.test(config)) throw new Error('Missing [db.migrations] section in supabase/config.toml.')
const sectionStart = config.search(section)
const afterStart = config.slice(sectionStart + config.match(section)[0].length)
const nextSection = afterStart.search(/^\[[^\]]+\]\s*$/m)
const sectionBody = nextSection < 0 ? afterStart : afterStart.slice(0, nextSection)
if (!/^\s*enabled\s*=\s*false\s*$/m.test(sectionBody)) throw new Error('Canonical config must keep migrations disabled outside the staging workdir.')
config = config.replace(/(^\[db\.migrations\]\s*\n)([\s\S]*?)(?=^\[|\s*$)/m, (whole, header, body) => header + body.replace(/(^\s*enabled\s*=\s*)false(\s*$)/m, '$1true$2'))
await writeFile(stagedConfigPath, config, 'utf8')

for (let i = 0; i < manifest.entries.length; i += 1) {
  const entry = manifest.entries[i]
  if (entry.sequence !== i + 1 || !/^\d{14}$/.test(entry.version)) throw new Error('Invalid migration sequence or version: ' + entry.file)
  const contents = await readFile(join(sourceDirectory, entry.file))
  const header = Buffer.from('blob ' + contents.length + '\0')
  const hash = createHash('sha1').update(Buffer.concat([header, contents])).digest('hex')
  if (hash !== entry.gitBlobSha1) throw new Error('Migration provenance hash mismatch: ' + entry.file)
  await writeFile(join(output, 'supabase', 'migrations', entry.version + '_' + entry.file), contents, { flag: 'wx' })
}
console.log('Materialized ' + manifest.entries.length + ' verified migration(s) into ' + output)
console.log('Only the temporary copy enables CLI migrations; canonical repository config remains disabled.')
