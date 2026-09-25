// build_history.mjs — source unique de l'historique carburant.
//
// Construit l'historique de chaque pays à partir de l'EU Weekly Oil Bulletin
// (SP95 + Gazole), enrichit la France avec E10/SP98/E85 (roulez-eco.fr),
// valide le résultat, puis écrit :
//   - dist/<pays>.json            → poussé tel quel dans le KV par seed_kv.mjs
//   - assets/data/history.json    → asset FR embarqué dans l'app (= dist/fr.json)
//
// Un pays invalide n'est pas écrit (le KV garde sa valeur précédente) et le
// script sort en code 1 pour que la CI signale l'échec.
//
// Usage : node build_history.mjs [fr,be,…]

import { readFileSync, writeFileSync, mkdirSync, rmSync, appendFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, resolve } from 'path';
import {
  EU_BULLETIN_HISTORY_URL, COUNTRY_CODES, downloadBuffer, readBulletin, parseCountry,
} from './fuel_parser.mjs';
import { downloadFrOpenData, parseFrOpenData } from './fr_open_data_parser.mjs';
import { assertValidHistory } from './validate_history.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
export const DIST_DIR = resolve(__dirname, 'dist');
const ASSET_PATH = resolve(__dirname, '../../assets/data/history.json');
const FR_ONLY_FUELS = ['E10', 'SP98', 'E85'];

const allCountries = Object.keys(COUNTRY_CODES);
const countries = process.argv[2]
  ? process.argv[2].split(',').map(c => c.trim().toLowerCase())
  : allCountries;
const unknown = countries.filter(c => !allCountries.includes(c));
if (unknown.length) {
  console.error(`❌  Pays inconnus : ${unknown.join(', ')}. Disponibles : ${allCountries.join(', ')}`);
  process.exit(1);
}

rmSync(DIST_DIR, { recursive: true, force: true });
mkdirSync(DIST_DIR, { recursive: true });

console.log('📥  Téléchargement EU Oil Bulletin…');
const workbook = readBulletin(await downloadBuffer(EU_BULLETIN_HISTORY_URL));

const failures = [];
const summary = [];

for (const country of countries) {
  try {
    let { history } = parseCountry(workbook, country);
    let previous;
    if (country === 'fr') {
      previous = readAsset();
      history = await enrichFr(history, previous);
    }
    assertValidHistory(`FUEL:${country}`, history, { previous });

    const json = JSON.stringify({ history }, null, 2);
    writeFileSync(resolve(DIST_DIR, `${country}.json`), json, 'utf8');
    if (country === 'fr') writeAssetIfChanged(json);

    const last = history.at(-1);
    const line = `${country.toUpperCase()} : ${history.length} semaines, dernière ${last.name}`;
    console.log(`✅  ${line}`);
    summary.push(`- ✅ ${line}`);
  } catch (e) {
    console.error(`❌  ${country.toUpperCase()} : ${e.message}`);
    failures.push(country);
    summary.push(`- ❌ ${country.toUpperCase()} : ${e.message.split('\n').join(' ')}`);
  }
}

if (process.env.GITHUB_STEP_SUMMARY) {
  appendFileSync(process.env.GITHUB_STEP_SUMMARY, `### Historique carburant\n${summary.join('\n')}\n`);
}
if (failures.length) {
  console.error(`\n❌  Échec pour : ${failures.join(', ')}`);
  process.exit(1);
}

// ─────────────────────────────────────────────────────────────────────────────

function readAsset() {
  try {
    return JSON.parse(readFileSync(ASSET_PATH, 'utf8')).history;
  } catch {
    console.log('ℹ️   history.json introuvable — sera créé');
    return undefined;
  }
}

function writeAssetIfChanged(json) {
  let current = '';
  try { current = readFileSync(ASSET_PATH, 'utf8'); } catch { /* absent */ }
  if (current === json) {
    console.log('ℹ️   history.json déjà à jour');
    return;
  }
  writeFileSync(ASSET_PATH, json, 'utf8');
  console.log('📝  history.json mis à jour');
}

// E10/SP98/E85 : valeurs déjà connues (asset) puis données fraîches de l'année.
// Dégradation gracieuse : sans roulez-eco.fr, on garde les valeurs connues.
async function enrichFr(history, previous = []) {
  const known = new Map(previous.map(e => [e.name, e]));
  const fresh = new Map();
  try {
    const year = new Date().getUTCFullYear();
    const hasPrevYear = previous.some(e => e.name.startsWith(`${year - 1}-`) && e.E10);
    for (const y of hasPrevYear ? [year] : [year - 1, year]) {
      console.log(`📥  Données carburants FR ${y}…`);
      for (const [week, data] of parseFrOpenData(await downloadFrOpenData(y))) {
        fresh.set(week, Object.assign(fresh.get(week) ?? {}, data));
      }
    }
  } catch (e) {
    console.warn(`⚠️   Données FR indisponibles (${e.message}) — E10/SP98/E85 non rafraîchis`);
  }

  return history.map(entry => {
    const merged = { ...entry };
    for (const source of [known.get(entry.name), fresh.get(entry.name)]) {
      for (const f of FR_ONLY_FUELS) if (source?.[f] != null) merged[f] = source[f];
    }
    return merged;
  });
}
