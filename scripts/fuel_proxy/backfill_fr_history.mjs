// backfill_fr_history.mjs — télécharge les données E10/SP98/E85 FR depuis 2007.
// Usage : node backfill_fr_history.mjs
// One-shot : skippe les années déjà présentes dans history.json.

import { readFileSync, writeFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, resolve } from 'path';
import { downloadFrOpenData, parseFrOpenData } from './fr_open_data_parser.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ASSET_PATH = resolve(__dirname, '../../assets/data/history.json');

const existing = JSON.parse(readFileSync(ASSET_PATH, 'utf8'));
const existingMap = new Map(existing.history.map(e => [e.name, e]));

const currentYear = new Date().getFullYear();
const START_YEAR = 2007;

for (let year = START_YEAR; year <= currentYear; year++) {
  const hasE10ForYear = existing.history.some(
    e => e.name.startsWith(`${year}-`) && e.E10
  );
  if (hasE10ForYear) {
    console.log(`⏭   ${year} — déjà enrichi, skip`);
    continue;
  }

  process.stdout.write(`📥  ${year}… `);
  try {
    const xmlText = await downloadFrOpenData(year);
    const yearMap = parseFrOpenData(xmlText);
    let count = 0;
    for (const [week, data] of yearMap) {
      const entry = existingMap.get(week);
      if (!entry) continue;
      if (data.E10  != null) { entry.E10  = data.E10;  count++; }
      if (data.SP98 != null) entry.SP98 = data.SP98;
      if (data.E85  != null) entry.E85  = data.E85;
    }
    console.log(`${yearMap.size} semaines parsées, ${count} semaines enrichies`);
  } catch (e) {
    console.warn(`⚠️  erreur : ${e.message}`);
  }
}

const enriched = { history: [...existingMap.values()] };
writeFileSync(ASSET_PATH, JSON.stringify(enriched, null, 2), 'utf8');

const total = enriched.history.filter(e => e.E10).length;
console.log(`\n✅  history.json sauvegardé — ${total} semaines avec E10`);
