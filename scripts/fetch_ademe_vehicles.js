#!/usr/bin/env node
/**
 * fetch_ademe_vehicles.js
 *
 * Construit assets/data/vehicles.json à partir de deux sources ADEME :
 *
 *   1. data.gouv.fr 2015 (NEDC, ~20 000 lignes, couverture 2001-2015)
 *      — format classique : energ / conso_mixte
 *
 *   2. data.ademe.fr Car Labelling (WLTP, ~3 600 lignes, couverture 2019+)
 *      — format WLTP  : Energie / Conso vitesse mixte Min+Max
 *
 * Priorité : WLTP > 2015 > existant (pour les doublons).
 *
 * Usage: node scripts/fetch_ademe_vehicles.js [--output <path>] [--dry-run]
 * Dépendances: aucune (Node.js stdlib, Node 18+)
 */

const https = require('https');
const zlib  = require('zlib');
const fs    = require('fs');
const path  = require('path');

// ---------------------------------------------------------------------------
// Config
// ---------------------------------------------------------------------------

const URL_2015 =
  'https://static.data.gouv.fr/resources/emissions-de-co2-et-de-polluants-des-vehicules-commercialises-en-france/20151015-121340/fic_etiq_edition_40-mars-2015.zip';

const URL_WLTP =
  'https://data.ademe.fr/data-fair/api/v1/datasets/ademe-car-labelling/data-files/ADEME-CarLabelling.csv';

const OUTPUT_PATH = (() => {
  const i = process.argv.indexOf('--output');
  return i !== -1 ? process.argv[i + 1]
    : path.join(__dirname, '..', 'assets', 'data', 'vehicles.json');
})();

const DRY_RUN = process.argv.includes('--dry-run');

// ---------------------------------------------------------------------------
// Fuel mappings
// ---------------------------------------------------------------------------

// Dataset 2015 (codes courts)
const ENERGY_2015 = {
  ES:    'SP95',
  GO:    'Gazole',
  EH:    'SP95',   // hybride essence
  GH:    'Gazole', // hybride gazole
  EE:    'E85',    // ethanol/essence
  FE:    'E85',    // flex-fuel
  EL:    null,
  GN:    null,
  'ES/GN': null,
  'GN/ES': null,
  'ES/GP': null,
  'GP/ES': null,
  GL:    null,
};

// Dataset WLTP (libellés longs)
const ENERGY_WLTP = {
  'ESSENCE':          'SP95',
  'GAZOLE':           'Gazole',
  'SUPERETHANOL':     'E85',
  'ESS+ELEC HNR':     'SP95',
  'GAZ+ELEC HNR':     'Gazole',
  'ELEC+ESSENC HR':   'SP95',
  'ELEC+GAZOLE HR':   'Gazole',
  'ELECTRIC':         null,
  'ESS+G.P.L.':       null,
  'HYDROGENE':        null,
  'GPL':              null,
  'GNV':              null,
  'GNVL':             null,
};

// Normalisation marques
const BRAND_FIX = {
  'B.M.W.':        'BMW',
  'ALFA ROMEO':    'ALFA-ROMEO',
  'LAND-ROVER':    'LAND ROVER',
  'ROLLS ROYCE':   'ROLLS-ROYCE',
  'MERCEDES BENZ': 'MERCEDES',
  'MERCEDES-BENZ': 'MERCEDES',
  'VW':            'VOLKSWAGEN',
};

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

function fetchBuf(url) {
  return new Promise((resolve, reject) => {
    https.get(url, { headers: { 'User-Agent': 'carbu-simul-fetch/3.0' } }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location)
        return resolve(fetchBuf(res.headers.location));
      if (res.statusCode !== 200)
        return reject(new Error(`HTTP ${res.statusCode} — ${url}`));
      const chunks = [];
      res.on('data', c => chunks.push(c));
      res.on('end', () => resolve(Buffer.concat(chunks)));
      res.on('error', reject);
    }).on('error', reject);
  });
}

async function fetchText(url) {
  const buf = await fetchBuf(url);
  const s = buf.charCodeAt ? buf : buf;
  const str = s.toString('utf8');
  return str.charCodeAt(0) === 0xFEFF ? str.slice(1) : str;
}

async function fetchZipSingleCSV(url, encoding = 'latin1') {
  const buf = await fetchBuf(url);
  const nameLen  = buf.readUInt16LE(26);
  const extraLen = buf.readUInt16LE(28);
  const dataStart = 30 + nameLen + extraLen;
  const compSize  = buf.readUInt32LE(18);
  return new Promise((resolve, reject) => {
    zlib.inflateRaw(buf.slice(dataStart, dataStart + compSize), (err, inflated) => {
      if (err) reject(err);
      else resolve(inflated.toString(encoding));
    });
  });
}

function parseLine(line, sep = ';') {
  const fields = [];
  let cur = '';
  let inQ = false;
  for (let i = 0; i < line.length; i++) {
    const c = line[i];
    if (c === '"') {
      if (inQ && line[i + 1] === '"') { cur += '"'; i++; } else inQ = !inQ;
    } else if (c === sep && !inQ) { fields.push(cur.trim()); cur = ''; }
    else cur += c;
  }
  fields.push(cur.trim());
  return fields;
}

function norm(s) {
  return (s ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toUpperCase().trim();
}

function normBrand(raw) {
  const s = norm(raw);
  return BRAND_FIX[s] ?? s;
}

function toFloat(s) {
  const n = parseFloat((s ?? '').replace(',', '.'));
  return isNaN(n) ? null : n;
}

function round1(x) { return Math.round(x * 10) / 10; }

/** Ajoute une entrée dans l'accumulateur de déduplication. */
function accAdd(acc, brand, model, descRaw, fuel, conso) {
  if (!brand || !model || !fuel || !conso || conso <= 0 || conso > 30) return;
  const key = `${brand}||${model}||${descRaw}||${fuel}`;
  if (!acc.has(key)) acc.set(key, { brand, model, descRaw, fuel, consos: [] });
  acc.get(key).consos.push(conso);
}

/** Transforme l'accumulateur en catalog brand→model→version→spec. */
function accToCatalog(acc) {
  const catalog = {};
  for (const { brand, model, descRaw, fuel, consos } of acc.values()) {
    const avg = round1(consos.reduce((a, b) => a + b, 0) / consos.length);
    const vk  = descRaw ? `${descRaw} (${fuel})` : `${model} (${fuel})`;
    if (!catalog[brand])        catalog[brand] = {};
    if (!catalog[brand][model]) catalog[brand][model] = {};
    catalog[brand][model][vk] = { fuel, conso: avg };
  }
  return catalog;
}

/** Fusionne src dans dst (src prioritaire). */
function merge(dst, src) {
  let added = 0, updated = 0;
  for (const [brand, models] of Object.entries(src)) {
    if (!dst[brand]) dst[brand] = {};
    for (const [model, versions] of Object.entries(models)) {
      if (!dst[brand][model]) dst[brand][model] = {};
      for (const [version, spec] of Object.entries(versions)) {
        if (dst[brand][model][version]) updated++;
        else added++;
        dst[brand][model][version] = spec;
      }
    }
  }
  return { added, updated };
}

function stats(catalog) {
  const brands   = Object.keys(catalog).length;
  const models   = Object.values(catalog).reduce((s, b) => s + Object.keys(b).length, 0);
  const versions = Object.values(catalog).reduce((s, b) =>
    s + Object.values(b).reduce((ss, m) => ss + Object.keys(m).length, 0), 0);
  const consos = [];
  const fuel   = {};
  Object.values(catalog).forEach(b => Object.values(b).forEach(m =>
    Object.values(m).forEach(v => { consos.push(v.conso); fuel[v.fuel] = (fuel[v.fuel] || 0) + 1; })
  ));
  const avg = consos.length ? Math.round(consos.reduce((a, b) => a + b, 0) / consos.length * 100) / 100 : 7.5;
  return { brands, models, versions, avg, fuel };
}

// ---------------------------------------------------------------------------
// Parsers
// ---------------------------------------------------------------------------

function parse2015(text) {
  const lines = text.split('\n').filter(l => l.trim());
  console.log(`  ${lines.length.toLocaleString()} lignes`);
  // Colonnes : 0=brand, 1=model, 4=dscom, 7=energ, 15=conso_mixte
  const acc = new Map();
  let skipped = 0;
  for (let i = 1; i < lines.length; i++) {
    const f = parseLine(lines[i]);
    if (f.length < 16) { skipped++; continue; }
    const energRaw = (f[7] ?? '').trim().toUpperCase();
    if (!(energRaw in ENERGY_2015)) { skipped++; continue; }
    const appFuel = ENERGY_2015[energRaw];
    if (!appFuel) { skipped++; continue; }
    const conso = toFloat(f[15]);
    if (!conso || conso <= 0 || conso > 30) { skipped++; continue; }
    const brand   = normBrand(f[0]);
    const model   = norm(f[1]);
    const descRaw = norm(f[4]);
    accAdd(acc, brand, model, descRaw, appFuel, conso);
  }
  const cat = accToCatalog(acc);
  const s = stats(cat);
  console.log(`  → ${s.brands} marques | ${s.models} modèles | ${s.versions} versions | ${skipped} ignorées`);
  return cat;
}

function parseWLTP(text) {
  const lines = text.split('\n').filter(l => l.trim());
  console.log(`  ${lines.length.toLocaleString()} lignes`);
  // Colonnes : 0=Marque, 1=Libellé modèle, 4=Description Commerciale, 5=Energie, 24=ConsoMin, 25=ConsoMax
  const acc = new Map();
  let skipped = 0;
  for (let i = 1; i < lines.length; i++) {
    const f = parseLine(lines[i]);
    if (f.length < 26) { skipped++; continue; }
    const energRaw = norm(f[5]);
    if (!(energRaw in ENERGY_WLTP)) { skipped++; continue; }
    const appFuel = ENERGY_WLTP[energRaw];
    if (!appFuel) { skipped++; continue; }
    const cMin = toFloat(f[24]);
    const cMax = toFloat(f[25]);
    const conso = cMin && cMax ? (cMin + cMax) / 2 : (cMin ?? cMax);
    if (!conso || conso <= 0 || conso > 30) { skipped++; continue; }
    const brand   = normBrand(f[0]);
    const model   = norm(f[1]) || norm(f[2]);
    const descRaw = norm(f[4]);
    accAdd(acc, brand, model, descRaw, appFuel, conso);
  }
  const cat = accToCatalog(acc);
  const s = stats(cat);
  console.log(`  → ${s.brands} marques | ${s.models} modèles | ${s.versions} versions | ${skipped} ignorées`);
  return cat;
}

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------

async function main() {
  // 1. Catalogue existant (base de départ)
  let catalog = {};
  if (fs.existsSync(OUTPUT_PATH)) {
    try {
      const existing = JSON.parse(fs.readFileSync(OUTPUT_PATH, 'utf8'));
      catalog = existing.data ?? {};
      const s = stats(catalog);
      console.log(`Existant : ${s.brands} marques | ${s.models} modèles | ${s.versions} versions`);
    } catch (e) {
      console.warn(`Impossible de lire l'existant : ${e.message}`);
    }
  }

  // 2. Dataset 2015 (NEDC, couverture 2001-2015) — couche intermédiaire
  console.log('\n[1/2] Téléchargement dataset 2015 (NEDC)…');
  const text2015 = await fetchZipSingleCSV(URL_2015, 'latin1');
  const cat2015  = parse2015(text2015);
  const r2015 = merge(catalog, cat2015);
  console.log(`  Ajoutées: ${r2015.added} | Mises à jour: ${r2015.updated}`);

  // 3. Dataset WLTP (couverture 2019+) — couche prioritaire
  console.log('\n[2/2] Téléchargement dataset WLTP (actuel)…');
  const textWLTP = await fetchText(URL_WLTP);
  const catWLTP  = parseWLTP(textWLTP);
  const rWLTP = merge(catalog, catWLTP);
  console.log(`  Ajoutées: ${rWLTP.added} | Mises à jour: ${rWLTP.updated}`);

  // 4. Stats finales
  const s = stats(catalog);
  console.log('\n--- Catalogue final ---');
  console.log(`Marques   : ${s.brands}`);
  console.log(`Modèles   : ${s.models}`);
  console.log(`Versions  : ${s.versions}`);
  console.log(`Conso moy.: ${s.avg} L/100km`);
  console.log('Distribution :');
  Object.entries(s.fuel).sort((a,b)=>b[1]-a[1]).forEach(([f,n])=>console.log(`  ${f}: ${n}`));

  if (DRY_RUN) { console.log('\n[dry-run] Écriture sautée.'); return; }

  const output = { fleet_average: s.avg, data: catalog };
  fs.mkdirSync(path.dirname(OUTPUT_PATH), { recursive: true });
  fs.writeFileSync(OUTPUT_PATH, JSON.stringify(output));
  const sizeKo = (fs.statSync(OUTPUT_PATH).size / 1024).toFixed(0);
  console.log(`\nFichier écrit : ${OUTPUT_PATH} (${sizeKo} Ko)`);
}

main().catch(err => {
  console.error('\nErreur fatale :', err.message);
  process.exit(1);
});
