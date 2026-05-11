import * as XLSX from 'xlsx';
import https from 'https';

export const COUNTRY_CODES = {
  fr: 'FR_', be: 'BE_', de: 'DE_', lu: 'LU_', it: 'IT_', es: 'ES_',
};

const FUEL_OFFSETS = {
  SP95:   1,  // Euro-super 95
  Gazole: 2,  // Gas oil automobile
};

export function toIsoWeek(raw) {
  let d;
  if (raw instanceof Date) {
    d = raw;
  } else if (typeof raw === 'number') {
    d = new Date(Math.round((raw - 25569) * 86400 * 1000));
  } else if (typeof raw === 'string') {
    d = new Date(raw);
  } else {
    return null;
  }
  if (isNaN(d.getTime())) return null;
  const tmp = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
  tmp.setUTCDate(tmp.getUTCDate() + 4 - (tmp.getUTCDay() || 7));
  const yearStart = new Date(Date.UTC(tmp.getUTCFullYear(), 0, 1));
  const week = Math.ceil(((tmp - yearStart) / 86400000 + 1) / 7);
  return `${tmp.getUTCFullYear()}-W${String(week).padStart(2, '0')}`;
}

export function parseCountry(workbook, country) {
  const ctrCode = COUNTRY_CODES[country];
  if (!ctrCode) throw new Error(`Pays non supporté : "${country}". Valeurs valides : ${Object.keys(COUNTRY_CODES).join(', ')}`);
  const sheet = workbook.Sheets['Prices with taxes'];
  if (!sheet) throw new Error('Feuille "Prices with taxes" introuvable dans l\'Excel');

  const rows = XLSX.utils.sheet_to_json(sheet, { header: 1, raw: true });
  if (rows.length < 4) throw new Error('Feuille trop courte');

  const firstDataRow = rows[3];
  let ctrCol = -1;
  for (let i = 0; i < firstDataRow.length; i++) {
    if (firstDataRow[i] === ctrCode) { ctrCol = i; break; }
  }
  if (ctrCol === -1) throw new Error(`Code "${ctrCode}" introuvable dans les données`);

  const weekMap = new Map();
  for (let i = 3; i < rows.length; i++) {
    const row = rows[i];
    const weekName = toIsoWeek(row[0]);
    if (!weekName) continue;
    const entry = { name: weekName };
    for (const [fuelKey, offset] of Object.entries(FUEL_OFFSETS)) {
      const rawPrice = row[ctrCol + offset];
      if (typeof rawPrice === 'number' && rawPrice > 0) {
        entry[fuelKey] = Math.round((rawPrice / 1000) * 1000) / 1000;
      }
    }
    if (entry.SP95 != null || entry.Gazole != null) weekMap.set(weekName, entry);
  }

  const history = Array.from(weekMap.values()).sort((a, b) => a.name.localeCompare(b.name));
  if (history.length === 0) throw new Error(`Aucune donnée pour ${ctrCode}`);
  return { history };
}

export function downloadBuffer(url, _depth = 0) {
  if (_depth > 5) return Promise.reject(new Error('Trop de redirections'));
  return new Promise((resolve, reject) => {
    https.get(url, { headers: { 'User-Agent': 'fuel-history-seed/1.0' } }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        return downloadBuffer(res.headers.location, _depth + 1).then(resolve).catch(reject);
      }
      if (res.statusCode !== 200) return reject(new Error(`HTTP ${res.statusCode}`));
      const chunks = [];
      res.on('data', c => chunks.push(c));
      res.on('end', () => resolve(Buffer.concat(chunks)));
      res.on('error', reject);
    }).on('error', reject);
  });
}
