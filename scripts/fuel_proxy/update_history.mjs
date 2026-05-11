/**
 * update_history.mjs — Met à jour assets/data/history.json avec les données EU Oil Bulletin.
 * Fusionne les nouvelles données SP95/Gazole avec l'historique existant (conserve E10/E85/SP98).
 *
 * Usage : node update_history.mjs
 * Doit être lancé depuis carbu-simul-mobile/scripts/fuel_proxy/
 */

import * as XLSX from 'xlsx';
import https from 'https';
import { writeFileSync, readFileSync } from 'fs';
import { resolve } from 'path';

const HISTORY_PATH = resolve('../../assets/data/history.json');

const EU_URL =
  'https://energy.ec.europa.eu/document/download/906e60ca-8b6a-44e7-8589-652854d2fd3f_en' +
  '?filename=Weekly_Oil_Bulletin_Prices_History_maticni_4web.xlsx';

function downloadBuffer(url) {
  return new Promise((resolve, reject) => {
    https.get(url, { headers: { 'User-Agent': 'update-history/1.0' } }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        return downloadBuffer(res.headers.location).then(resolve).catch(reject);
      }
      if (res.statusCode !== 200) return reject(new Error(`HTTP ${res.statusCode}`));
      const chunks = [];
      res.on('data', c => chunks.push(c));
      res.on('end', () => resolve(Buffer.concat(chunks)));
      res.on('error', reject);
    }).on('error', reject);
  });
}

function toIsoWeek(raw) {
  let d = raw instanceof Date ? raw
    : typeof raw === 'number' ? new Date(Math.round((raw - 25569) * 86400 * 1000))
    : new Date(raw);
  if (isNaN(d.getTime())) return null;
  const tmp = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
  tmp.setUTCDate(tmp.getUTCDate() + 4 - (tmp.getUTCDay() || 7));
  const ys = new Date(Date.UTC(tmp.getUTCFullYear(), 0, 1));
  const wk = Math.ceil(((tmp - ys) / 86400000 + 1) / 7);
  return `${tmp.getUTCFullYear()}-W${String(wk).padStart(2, '0')}`;
}

console.log('📥  Téléchargement EU Oil Bulletin…');
const buf = await downloadBuffer(EU_URL);
console.log(`✅  ${(buf.length / 1024 / 1024).toFixed(1)} MB`);

const wb = XLSX.read(buf, { type: 'buffer', cellDates: true });
const rows = XLSX.utils.sheet_to_json(wb.Sheets['Prices with taxes'], { header: 1, raw: true });
const frCol = rows[3].indexOf('FR_');
if (frCol === -1) throw new Error('Colonne FR_ introuvable dans l\'Excel');

const newMap = new Map();
for (let i = 3; i < rows.length; i++) {
  const row = rows[i];
  const wk = toIsoWeek(row[0]);
  if (!wk) continue;
  const entry = { name: wk };
  const sp95 = row[frCol + 1];
  const gazole = row[frCol + 2];
  if (typeof sp95 === 'number' && sp95 > 0) entry.SP95 = Math.round((sp95 / 1000) * 1000) / 1000;
  if (typeof gazole === 'number' && gazole > 0) entry.Gazole = Math.round((gazole / 1000) * 1000) / 1000;
  if (entry.SP95 || entry.Gazole) newMap.set(wk, entry);
}

const oldData = JSON.parse(readFileSync(HISTORY_PATH, 'utf8'));
const oldMap = new Map(oldData.history.map(e => [e.name.replace(' (Live)', ''), e]));

const allWeeks = [...new Set([...oldMap.keys(), ...newMap.keys()])].sort();
const merged = allWeeks.map(wk => {
  const entry = { name: wk };
  if (oldMap.has(wk)) Object.assign(entry, { ...oldMap.get(wk), name: wk });
  if (newMap.has(wk)) {
    if (newMap.get(wk).SP95) entry.SP95 = newMap.get(wk).SP95;
    if (newMap.get(wk).Gazole) entry.Gazole = newMap.get(wk).Gazole;
  }
  delete entry.GPL;
  return entry;
}).filter(e => e.SP95 || e.Gazole);

writeFileSync(HISTORY_PATH, JSON.stringify({ history: merged }, null, 2));
const last = merged[merged.length - 1];
console.log(`✅  history.json : ${merged.length} semaines, dernière : ${last.name} (Gazole: ${last.Gazole}, SP95: ${last.SP95})`);
