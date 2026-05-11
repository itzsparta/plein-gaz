/**
 * seed_kv.mjs — Popule le KV Cloudflare avec les données EU Oil Bulletin parsées.
 *
 * Structure de l'Excel (édition 2024+) :
 *   Feuille "Prices with taxes" — une seule feuille, multi-pays.
 *   Row 0 : codes colonnes (CTR, FR_price_with_tax_euro95, …)
 *   Row 1 : noms carburants (Euro-super 95, Gas oil automobile, …)
 *   Row 2 : unités (Date, 1000 l, …)
 *   Row 3+ : données — col 0 = date ISO, puis blocs de 7 col :
 *             [CTR_CODE, euro95, diesel, heatingOil, fuelOil1, fuelOil2, LPG]
 *   Prix en €/1000 L → diviser par 1000 pour obtenir €/L.
 *
 * Usage :
 *   node seed_kv.mjs              # tous les pays supportés
 *   node seed_kv.mjs fr           # France seulement
 *   node seed_kv.mjs fr,be,de     # plusieurs pays
 *
 * Prérequis :
 *   - Variable d'env CLOUDFLARE_API_TOKEN (token API Cloudflare)
 *   - En local : wrangler login OU export CLOUDFLARE_API_TOKEN=...
 *   - En CI (GitHub Actions) : secret CLOUDFLARE_API_TOKEN configuré
 */

import * as XLSX from 'xlsx';
import { downloadBuffer, parseCountry, COUNTRY_CODES } from './fuel_parser.mjs';
import { downloadFrOpenData, parseFrOpenData } from './fr_open_data_parser.mjs';

// ── Config ──────────────────────────────────────────────────────────────────

const KV_NAMESPACE_ID = 'cf14389095804975b78e3773810005e7';
const CF_ACCOUNT_ID   = '9137c20fb0cb95e78f7c0acf20bab737';

const EU_BULLETIN_HISTORY_URL =
  'https://energy.ec.europa.eu/document/download/906e60ca-8b6a-44e7-8589-652854d2fd3f_en' +
  '?filename=Weekly_Oil_Bulletin_Prices_History_maticni_4web.xlsx';

// ── Auth & KV push ────────────────────────────────────────────────────────────
// Deux modes :
//   1. CLOUDFLARE_API_TOKEN défini → REST API directe (CI/GitHub Actions)
//   2. Non défini → wrangler CLI avec auth OAuth locale (dev local)

const CF_TOKEN = process.env.CLOUDFLARE_API_TOKEN;

async function kvGetApi(accountId, key) {
  const url = `https://api.cloudflare.com/client/v4/accounts/${accountId}/storage/kv/namespaces/${KV_NAMESPACE_ID}/values/${encodeURIComponent(key)}`;
  const res = await fetch(url, { headers: { 'Authorization': `Bearer ${CF_TOKEN}` } });
  if (res.status === 404) return null;
  if (!res.ok) return null;
  try { return await res.json(); } catch { return null; }
}

async function kvPutApi(accountId, key, value) {
  const url = `https://api.cloudflare.com/client/v4/accounts/${accountId}/storage/kv/namespaces/${KV_NAMESPACE_ID}/values/${encodeURIComponent(key)}`;
  const res = await fetch(url, {
    method: 'PUT',
    headers: { 'Authorization': `Bearer ${CF_TOKEN}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(value),
  });
  const json = await res.json();
  if (!json.success) throw new Error(`KV PUT échoué : ${JSON.stringify(json.errors)}`);
}

async function kvPutWrangler(key, value) {
  const { execSync } = await import('child_process');
  const { writeFileSync, unlinkSync } = await import('fs');
  const { join } = await import('path');
  const { tmpdir } = await import('os');
  const tmpFile = join(tmpdir(), `fuel_kv_${key.replace(/[^a-z0-9]/gi, '_')}.json`);
  writeFileSync(tmpFile, JSON.stringify(value));
  try {
    execSync(
      `npx wrangler kv key put --remote --namespace-id ${KV_NAMESPACE_ID} "${key}" --path "${tmpFile}"`,
      { stdio: 'inherit', shell: true }
    );
  } finally {
    try { unlinkSync(tmpFile); } catch (_) {}
  }
}

async function kvGetWrangler(key) {
  const { execSync } = await import('child_process');
  try {
    const out = execSync(
      `npx wrangler kv key get --remote --namespace-id ${KV_NAMESPACE_ID} "${key}"`,
      { shell: true, stdio: ['pipe', 'pipe', 'pipe'] }
    );
    return JSON.parse(out.toString());
  } catch { return null; }
}

async function kvGet(accountId, key) {
  return CF_TOKEN ? kvGetApi(accountId, key) : kvGetWrangler(key);
}

async function kvPut(accountId, key, value) {
  if (CF_TOKEN) {
    await kvPutApi(accountId, key, value);
  } else {
    await kvPutWrangler(key, value);
  }
}

// ── Main ──────────────────────────────────────────────────────────────────────

const args = process.argv.slice(2);
const allCountries = Object.keys(COUNTRY_CODES);
const countries = args.length > 0
  ? args[0].split(',').map(c => c.trim().toLowerCase()).filter(c => allCountries.includes(c))
  : allCountries;

if (countries.length === 0) {
  console.error('Aucun pays valide. Disponibles :', allCountries.join(', '));
  process.exit(1);
}

const accountId = CF_TOKEN ? CF_ACCOUNT_ID : null;
if (CF_TOKEN) {
  console.log(`\n🔑  Account ID : ${accountId} (hardcodé)`);
} else {
  console.log('\n🔑  Pas de CLOUDFLARE_API_TOKEN — utilisation de wrangler CLI (auth OAuth locale).');
}

console.log(`\n📥  Téléchargement EU Oil Bulletin…`);
const buffer = await downloadBuffer(EU_BULLETIN_HISTORY_URL);
console.log(`✅  ${(buffer.length / 1024 / 1024).toFixed(1)} MB téléchargés`);

console.log(`\n📊  Parsing Excel…`);
const workbook = XLSX.read(buffer, { type: 'buffer', cellDates: true });

for (const country of countries) {
  process.stdout.write(`\n🌍  ${country.toUpperCase()}… `);
  try {
    const fresh = parseCountry(workbook, country);
    const freshMap = new Map(fresh.history.map(e => [e.name, e]));

    // GET existing KV to preserve E10/E85/SP98
    const existing = await kvGet(accountId, `FUEL:${country}`);

    let history;
    if (existing?.history?.length) {
      const oldMap = new Map(existing.history.map(e => [e.name, e]));
      const allWeeks = [...new Set([...oldMap.keys(), ...freshMap.keys()])].sort();
      history = allWeeks.map(wk => {
        const entry = oldMap.has(wk) ? { ...oldMap.get(wk) } : { name: wk };
        const eu = freshMap.get(wk);
        if (eu?.SP95)   entry.SP95   = eu.SP95;
        if (eu?.Gazole) entry.Gazole = eu.Gazole;
        return entry;
      }).filter(e => e.SP95 || e.Gazole);
    } else {
      history = fresh.history;
    }

    // FR uniquement : enrichir avec E10/SP98/E85 depuis roulez-eco.fr
    if (country === 'fr') {
      try {
        const year = new Date().getFullYear();
        const prevYear = year - 1;
        const hasPrevYearE10 = history.some(
          e => e.name.startsWith(`${prevYear}-`) && e.E10
        );
        const yearsToFetch = hasPrevYearE10 ? [year] : [prevYear, year];
        const frMap = new Map();
        for (const y of yearsToFetch) {
          const yearMap = parseFrOpenData(await downloadFrOpenData(y));
          for (const [week, data] of yearMap)
            frMap.set(week, Object.assign(frMap.get(week) ?? {}, data));
        }
        history = history.map(entry => {
          const fr = frMap.get(entry.name);
          if (!fr) return entry;
          const merged = { ...entry };
          if (fr.E10)  merged.E10  = fr.E10;
          if (fr.SP98) merged.SP98 = fr.SP98;
          if (fr.E85)  merged.E85  = fr.E85;
          return merged;
        });
        const enrichedCount = history.filter(e => e.E10).length;
        console.log(`  ✅  E10/SP98/E85 : ${enrichedCount} semaines enrichies`);
      } catch (e) {
        console.warn(`  ⚠️   FR open data indisponible: ${e.message}`);
      }
    }

    const last = history[history.length - 1];
    console.log(`${history.length} semaines, dernière : ${last.name}`);
    process.stdout.write(`  ⬆   KV PUT FUEL:${country}… `);
    await kvPut(accountId, `FUEL:${country}`, { history });
    console.log(`OK`);
  } catch (e) {
    console.error(`ERREUR: ${e.message}`);
  }
}

console.log(`\n✨  Seed terminé.\n`);
