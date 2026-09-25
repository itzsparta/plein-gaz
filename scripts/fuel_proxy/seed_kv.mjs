/**
 * seed_kv.mjs — pousse dans le KV Cloudflare les historiques construits par
 * build_history.mjs (dist/<pays>.json).
 *
 * Le KV reçoit exactement le contenu de dist/ : aucune fusion avec l'ancienne
 * valeur (une fusion par union y conservait à vie des semaines décalées).
 * Avant chaque écriture, la valeur en place est copiée sous FUEL:<pays>:prev
 * pour pouvoir revenir en arrière.
 *
 * Usage :
 *   node build_history.mjs && node seed_kv.mjs   # tous les pays construits
 *   node seed_kv.mjs fr,be                       # sous-ensemble
 *   node seed_kv.mjs --allow-shrink              # purge volontaire (ex. doublons)
 *
 * Auth :
 *   - CLOUDFLARE_API_TOKEN défini → REST API (CI)
 *   - sinon → wrangler CLI avec l'auth OAuth locale
 */

import { readFileSync, readdirSync, writeFileSync, unlinkSync } from 'fs';
import { execSync } from 'child_process';
import { join, resolve, dirname } from 'path';
import { tmpdir } from 'os';
import { fileURLToPath } from 'url';
import { assertValidHistory } from './validate_history.mjs';

const KV_NAMESPACE_ID = 'cf14389095804975b78e3773810005e7';
const CF_ACCOUNT_ID   = '9137c20fb0cb95e78f7c0acf20bab737';
const CF_TOKEN = process.env.CLOUDFLARE_API_TOKEN;
const DIST_DIR = resolve(dirname(fileURLToPath(import.meta.url)), 'dist');

const args = process.argv.slice(2);
const allowShrink = args.includes('--allow-shrink');
const only = args.find(a => !a.startsWith('--'))?.split(',').map(c => c.trim().toLowerCase());

let files;
try {
  files = readdirSync(DIST_DIR).filter(f => f.endsWith('.json'));
} catch {
  console.error('❌  dist/ introuvable — lancer build_history.mjs d\'abord');
  process.exit(1);
}
const countries = files.map(f => f.replace(/\.json$/, '')).filter(c => !only || only.includes(c));
if (countries.length === 0) {
  console.error('❌  Aucun pays à pousser');
  process.exit(1);
}

console.log(CF_TOKEN ? '🔑  API Cloudflare (CLOUDFLARE_API_TOKEN)' : '🔑  wrangler CLI (auth OAuth locale)');

const failures = [];
for (const country of countries) {
  const key = `FUEL:${country}`;
  try {
    const data = JSON.parse(readFileSync(join(DIST_DIR, `${country}.json`), 'utf8'));
    const current = await kvGet(key);   // null si absent, lève sur erreur réseau/auth
    assertValidHistory(key, data.history, { previous: current?.history, allowShrink });

    if (current) await kvPut(`${key}:prev`, current);
    await kvPut(key, data);
    console.log(`✅  ${key} : ${data.history.length} semaines, dernière ${data.history.at(-1).name}`);
  } catch (e) {
    console.error(`❌  ${key} : ${e.message}`);
    failures.push(country);
  }
}

if (failures.length) {
  console.error(`\n❌  KV non mis à jour pour : ${failures.join(', ')}`);
  process.exit(1);
}
console.log('\n✨  Seed terminé.');

// ── KV ────────────────────────────────────────────────────────────────────────

function kvUrl(key) {
  return `https://api.cloudflare.com/client/v4/accounts/${CF_ACCOUNT_ID}` +
    `/storage/kv/namespaces/${KV_NAMESPACE_ID}/values/${encodeURIComponent(key)}`;
}

async function kvGet(key) {
  if (!CF_TOKEN) return kvGetWrangler(key);
  const res = await fetch(kvUrl(key), { headers: { Authorization: `Bearer ${CF_TOKEN}` } });
  if (res.status === 404) return null;
  if (!res.ok) throw new Error(`KV GET ${key} : HTTP ${res.status} ${await res.text()}`);
  return res.json();
}

async function kvPut(key, value) {
  if (!CF_TOKEN) return kvPutWrangler(key, value);
  const res = await fetch(kvUrl(key), {
    method: 'PUT',
    headers: { Authorization: `Bearer ${CF_TOKEN}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(value),
  });
  const json = await res.json().catch(() => ({}));
  if (!res.ok || !json.success) throw new Error(`KV PUT ${key} : HTTP ${res.status} ${JSON.stringify(json.errors ?? json)}`);
}

function kvGetWrangler(key) {
  let out;
  try {
    out = execSync(
      `npx wrangler kv key get --remote --namespace-id ${KV_NAMESPACE_ID} "${key}"`,
      { shell: true, stdio: ['pipe', 'pipe', 'pipe'] },
    ).toString();
  } catch (e) {
    const msg = `${e.stdout ?? ''}${e.stderr ?? ''}`;
    if (/not found|404/i.test(msg)) return null;
    throw new Error(`wrangler kv key get ${key} : ${msg.trim().split('\n').at(-1)}`);
  }
  // wrangler répond "Value not found" (code 0) pour une clé absente.
  if (/^value not found/i.test(out.trim())) return null;
  return JSON.parse(out);
}

function kvPutWrangler(key, value) {
  const tmpFile = join(tmpdir(), `fuel_kv_${key.replace(/[^a-z0-9]/gi, '_')}.json`);
  writeFileSync(tmpFile, JSON.stringify(value));
  try {
    execSync(
      `npx wrangler kv key put --remote --namespace-id ${KV_NAMESPACE_ID} "${key}" --path "${tmpFile}"`,
      { stdio: 'inherit', shell: true },
    );
  } finally {
    try { unlinkSync(tmpFile); } catch { /* ignore */ }
  }
}
