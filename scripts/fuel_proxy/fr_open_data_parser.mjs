import { inflateRawSync } from 'node:zlib';
import { downloadBuffer, toIsoWeek } from './fuel_parser.mjs';

const FR_XML_URL = year => `https://donnees.roulez-eco.fr/opendata/annee/${year}`;
const TARGET_FUELS = new Set(['E10', 'SP98', 'E85']);

export async function downloadFrOpenData(year = new Date().getFullYear()) {
  const buf = await downloadBuffer(FR_XML_URL(year));
  return new TextDecoder().decode(extractFirstFileFromZip(buf));
}

export function parseFrOpenData(xmlText) {
  const tagRe = /<prix\b([^/]*)\/>/g;
  const acc = new Map();

  for (const m of xmlText.matchAll(tagRe)) {
    const tag = m[1];
    const nom    = attr(tag, 'nom');
    if (!TARGET_FUELS.has(nom)) continue;
    const maj    = attr(tag, 'maj');
    const valeur = parseFloat(attr(tag, 'valeur'));
    if (!maj || isNaN(valeur) || valeur <= 0) continue;
    const week = toIsoWeek(maj.substring(0, 10));
    if (!week) continue;
    if (!acc.has(week)) acc.set(week, new Map());
    const byFuel = acc.get(week);
    if (!byFuel.has(nom)) byFuel.set(nom, { sum: 0, count: 0 });
    const e = byFuel.get(nom);
    e.sum += valeur;
    e.count++;
  }

  const result = new Map();
  for (const [week, byFuel] of acc) {
    const entry = {};
    for (const [fuel, { sum, count }] of byFuel) {
      const avg = sum / count;
      // Avant 2022, roulez-eco.fr renvoyait les prix en €/1000 L (valeurs > 5)
      entry[fuel] = Math.round((avg > 5 ? avg / 1000 : avg) * 1000) / 1000;
    }
    result.set(week, entry);
  }
  return result;
}

// Extracts the first file from a standard ZIP using node:zlib (no extra deps).
function extractFirstFileFromZip(buf) {
  const u32 = o => buf[o] | (buf[o+1]<<8) | (buf[o+2]<<16) | (buf[o+3]<<24);
  const u16 = o => buf[o] | (buf[o+1]<<8);

  if (u32(0) !== 0x04034b50) throw new Error('Not a ZIP file');

  const method       = u16(8);
  const compressedSz = u32(18);
  const filenameLen  = u16(26);
  const extraLen     = u16(28);
  const dataStart    = 30 + filenameLen + extraLen;
  const data         = buf.slice(dataStart, dataStart + compressedSz);

  if (method === 0) return data;
  if (method === 8) return inflateRawSync(data);
  throw new Error(`ZIP compression ${method} non supportée`);
}

function attr(tag, name) {
  const m = tag.match(new RegExp(`\\b${name}="([^"]*)"`));
  return m ? m[1] : null;
}
