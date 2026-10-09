import * as XLSX from 'xlsx';
import https from 'https';

// URL stable du fichier historique (document UUID Drupal — mis à jour sans changer l'UUID).
// Si elle cesse de fonctionner, reprendre le lien "History" depuis :
//   https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en
export const EU_BULLETIN_HISTORY_URL =
  'https://energy.ec.europa.eu/document/download/906e60ca-8b6a-44e7-8589-652854d2fd3f_en' +
  '?filename=Weekly_Oil_Bulletin_Prices_History_maticni_4web.xlsx';

export const COUNTRY_CODES = {
  fr: 'FR_', be: 'BE_', de: 'DE_', lu: 'LU_', it: 'IT_', es: 'ES_',
};

const FUEL_OFFSETS = {
  SP95:   1,  // Euro-super 95
  Gazole: 2,  // Gas oil automobile
};

const DAY_MS = 86400000;

/**
 * Convertit une date en "YYYY-Www" (ISO-8601), en UTC uniquement.
 * Accepte une Date, un numéro de série Excel ou une chaîne "YYYY-MM-DD…".
 * Aucun champ local (getFullYear, getDate…) : le résultat ne dépend pas
 * du fuseau de la machine (CI en UTC vs poste en Europe/Paris).
 */
export function toIsoWeek(raw) {
  const ms = toUtcDayMs(raw);
  return ms == null ? null : isoWeekOfUtcDay(ms);
}

function toUtcDayMs(raw) {
  let ms;
  if (raw instanceof Date) {
    ms = Date.UTC(raw.getUTCFullYear(), raw.getUTCMonth(), raw.getUTCDate());
  } else if (typeof raw === 'number') {
    // Numéro de série Excel (jours depuis 1899-12-30)
    ms = Math.round(raw - 25569) * DAY_MS;
  } else if (typeof raw === 'string') {
    const m = raw.match(/^(\d{4})-(\d{2})-(\d{2})/);
    ms = m ? Date.UTC(+m[1], +m[2] - 1, +m[3]) : NaN;
  } else {
    return null;
  }
  return Number.isFinite(ms) ? ms : null;
}

function isoWeekOfUtcDay(ms) {
  const tmp = new Date(ms);
  tmp.setUTCDate(tmp.getUTCDate() + 4 - (tmp.getUTCDay() || 7));
  const yearStart = Date.UTC(tmp.getUTCFullYear(), 0, 1);
  const week = Math.ceil(((tmp - yearStart) / DAY_MS + 1) / 7);
  return `${tmp.getUTCFullYear()}-W${String(week).padStart(2, '0')}`;
}

/**
 * Lit l'Excel EU. Toujours sans `cellDates` : SheetJS convertit alors les
 * dates en heure locale (lundi 00:00 devient dimanche 23:59:39 selon le
 * fuseau), ce qui décalait certaines semaines d'un cran.
 */
export function readBulletin(buffer) {
  return XLSX.read(buffer, { type: 'buffer', cellDates: false });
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
    // Semaine ISO du lundi de publication du bulletin.
    const weekName = toIsoWeek(row[0]);
    if (!weekName) continue;
    const entry = { name: weekName };
    for (const [fuelKey, offset] of Object.entries(FUEL_OFFSETS)) {
      const rawPrice = row[ctrCol + offset];
      if (typeof rawPrice === 'number' && rawPrice > 0) {
        entry[fuelKey] = Math.round((rawPrice / 1000) * 1000) / 1000;
      }
    }
    if (entry.SP95 == null && entry.Gazole == null) continue;
    if (weekMap.has(weekName)) {
      throw new Error(`Semaine ${weekName} en double pour ${ctrCode} (ligne ${i + 1})`);
    }
    weekMap.set(weekName, entry);
  }

  const history = Array.from(weekMap.values()).sort((a, b) => a.name.localeCompare(b.name));
  if (history.length === 0) throw new Error(`Aucune donnée pour ${ctrCode}`);
  return { history };
}

export function downloadBuffer(url, _depth = 0) {
  if (_depth > 5) return Promise.reject(new Error('Trop de redirections'));
  return new Promise((resolve, reject) => {
    const req = https.get(url, { headers: { 'User-Agent': 'fuel-history-seed/1.0' } }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        res.resume();
        const next = new URL(res.headers.location, url).toString();
        return downloadBuffer(next, _depth + 1).then(resolve).catch(reject);
      }
      if (res.statusCode !== 200) {
        res.resume();
        return reject(new Error(`HTTP ${res.statusCode} sur ${url}`));
      }
      const chunks = [];
      res.on('data', c => chunks.push(c));
      res.on('end', () => resolve(Buffer.concat(chunks)));
      res.on('error', reject);
    });
    req.setTimeout(120000, () => req.destroy(new Error(`Timeout sur ${url}`)));
    req.on('error', reject);
  });
}
