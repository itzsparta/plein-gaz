import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as XLSX from 'xlsx';
import { toIsoWeek, parseCountry, readBulletin } from '../fuel_parser.mjs';

test('toIsoWeek: string date → semaine ISO', () => {
  assert.equal(toIsoWeek('2024-01-08'), '2024-W02');
});

test('toIsoWeek: Date object → semaine ISO', () => {
  assert.equal(toIsoWeek(new Date(Date.UTC(2024, 0, 8))), '2024-W02');
});

test('toIsoWeek: numéro de série Excel → format YYYY-Www', () => {
  // 45292 = 2024-01-01 → W01
  const result = toIsoWeek(45292);
  assert.match(result, /^\d{4}-W\d{2}$/);
  assert.equal(result, '2024-W01');
});

test('toIsoWeek: null → null', () => {
  assert.equal(toIsoWeek(null), null);
});

test('toIsoWeek: chaîne invalide → null', () => {
  assert.equal(toIsoWeek('pas-une-date'), null);
});

test('parseCountry: extrait SP95 et Gazole pour FR', () => {
  // Prix bruts en €/1000 L → 1912 = 1.912 €/L, 1821 = 1.821 €/L
  const rows = [
    [''],  // row 0 — codes colonnes (non utilisé par le parser)
    [''],  // row 1 — noms carburants
    [''],  // row 2 — unités
    ['2024-01-08', null, null, null, null, null, null, null, 'FR_', 1912, 1821],
  ];
  const ws = XLSX.utils.aoa_to_sheet(rows);
  const wb = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(wb, ws, 'Prices with taxes');

  const result = parseCountry(wb, 'fr');
  assert.equal(result.history.length, 1);
  assert.equal(result.history[0].name, '2024-W02');
  assert.equal(result.history[0].SP95, 1.912);
  assert.equal(result.history[0].Gazole, 1.821);
});

test('parseCountry: ignore les lignes avec prix = 0', () => {
  const rows = [
    [''], [''], [''],
    ['2024-01-08', null, null, null, null, null, null, null, 'FR_', 0, 0],
  ];
  const ws = XLSX.utils.aoa_to_sheet(rows);
  const wb = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(wb, ws, 'Prices with taxes');

  assert.throws(() => parseCountry(wb, 'fr'), /Aucune donnée/);
});

test('parseCountry: feuille manquante → erreur', () => {
  const wb = XLSX.utils.book_new();
  assert.throws(() => parseCountry(wb, 'fr'), /Prices with taxes/);
});

test('toIsoWeek: indépendant du fuseau (Date à minuit UTC)', () => {
  assert.equal(toIsoWeek(new Date(Date.UTC(2005, 3, 4))), '2005-W14');
  assert.equal(toIsoWeek('2005-04-04T00:30:00'), '2005-W14');
});

test('toIsoWeek: numéro de série du bulletin → semaine ISO du lundi', () => {
  // 46286 = lundi 2026-09-21 ; 38446 = lundi 2005-04-04 (lendemain de Pâques)
  assert.equal(toIsoWeek(46286), '2026-W39');
  assert.equal(toIsoWeek(38446), '2005-W14');
});

test('parseCountry: dates en numéro de série, via readBulletin (sans cellDates)', () => {
  const rows = [[''], [''], [''],
    [46286, 'FR_', 1912, 1821],
    [46279, 'FR_', 1900, 1810],
  ];
  const wb = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet(rows), 'Prices with taxes');
  const reread = readBulletin(XLSX.write(wb, { type: 'buffer', bookType: 'xlsx' }));
  const names = parseCountry(reread, 'fr').history.map(e => e.name);
  assert.deepEqual(names, ['2026-W38', '2026-W39']);
});

test('parseCountry: deux bulletins sur la même semaine → erreur', () => {
  const rows = [[''], [''], [''],
    ['2024-01-08', 'FR_', 1912, 1821],
    ['2024-01-09', 'FR_', 1900, 1810],
  ];
  const wb = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet(rows), 'Prices with taxes');
  assert.throws(() => parseCountry(wb, 'fr'), /en double/);
});
