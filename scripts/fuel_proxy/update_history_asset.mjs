// scripts/fuel_proxy/update_history_asset.mjs
import * as XLSX from 'xlsx';
import { readFileSync, writeFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, resolve } from 'path';
import { downloadBuffer, parseCountry } from './fuel_parser.mjs';
import { downloadFrOpenData, parseFrOpenData } from './fr_open_data_parser.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ASSET_PATH = resolve(__dirname, '../../assets/data/history.json');

const EU_BULLETIN_HISTORY_URL =
  'https://energy.ec.europa.eu/document/download/906e60ca-8b6a-44e7-8589-652854d2fd3f_en' +
  '?filename=Weekly_Oil_Bulletin_Prices_History_maticni_4web.xlsx';

console.log('📥  Téléchargement EU Oil Bulletin…');
const buffer = await downloadBuffer(EU_BULLETIN_HISTORY_URL);
console.log(`✅  ${(buffer.length / 1024 / 1024).toFixed(1)} MB téléchargés`);

const workbook = XLSX.read(buffer, { type: 'buffer', cellDates: true });
const fresh = parseCountry(workbook, 'fr');

if (fresh.history.length === 0) {
  console.error('❌  Aucune semaine parsée — abort');
  process.exit(1);
}

let existing = { history: [] };
try {
  existing = JSON.parse(readFileSync(ASSET_PATH, 'utf8'));
} catch {
  console.log('ℹ️   history.json introuvable — sera créé');
}

const existingLastWeek = existing.history.length > 0
  ? existing.history[existing.history.length - 1].name : '';
const freshLastWeek = fresh.history[fresh.history.length - 1].name;
if (freshLastWeek < existingLastWeek) {
  console.error(`❌  Régression : ${freshLastWeek} < ${existingLastWeek} — abort`);
  process.exit(1);
}

// Enrich with FR open data (E10/SP98/E85) — dégradation gracieuse si indisponible
// Downloads previous year too on first run (when no E10 data exists for it yet).
let frMap = new Map();
try {
  const year = new Date().getFullYear();
  const prevYear = year - 1;
  const hasPrevYearE10 = existing.history.some(
    e => e.name.startsWith(`${prevYear}-`) && e.E10
  );
  const yearsToFetch = hasPrevYearE10 ? [year] : [prevYear, year];

  for (const y of yearsToFetch) {
    console.log(`📥  Téléchargement données carburants FR ${y}…`);
    const xmlText = await downloadFrOpenData(y);
    const yearMap = parseFrOpenData(xmlText);
    for (const [week, data] of yearMap) {
      frMap.set(week, Object.assign(frMap.get(week) ?? {}, data));
    }
    console.log(`✅  ${yearMap.size} semaines FR ${y} parsées`);
  }
} catch (e) {
  console.warn(`⚠️   Données FR indisponibles (${e.message}) — SP95+Gazole uniquement`);
}

// Merge strategy:
//   1. SP95/Gazole always from EU Bulletin (fresh)
//   2. E10/SP98/E85 preserved from existing history.json (previous runs)
//   3. E10/SP98/E85 overridden by fresh FR open data where available
const existingMap = new Map(existing.history.map(e => [e.name, e]));
const enriched = {
  history: fresh.history.map(entry => {
    const merged = { ...entry };
    const prev = existingMap.get(entry.name);
    if (prev?.E10)  merged.E10  = prev.E10;
    if (prev?.SP98) merged.SP98 = prev.SP98;
    if (prev?.E85)  merged.E85  = prev.E85;
    const fr = frMap.get(entry.name);
    if (fr?.E10)  merged.E10  = fr.E10;
    if (fr?.SP98) merged.SP98 = fr.SP98;
    if (fr?.E85)  merged.E85  = fr.E85;
    return merged;
  }),
};

const newJson = JSON.stringify(enriched, null, 2);
const existingJson = JSON.stringify(existing, null, 2);
if (newJson === existingJson) {
  console.log('✅  history.json déjà à jour — aucune modification');
  process.exit(0);
}

writeFileSync(ASSET_PATH, newJson, 'utf8');
const last = enriched.history[enriched.history.length - 1];
console.log(
  `✅  history.json mis à jour : ${enriched.history.length} semaines, ` +
  `dernière : ${last.name}` +
  (last.E10 ? ` (E10: ${last.E10})` : '')
);
