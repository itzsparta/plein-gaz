import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as XLSX from 'xlsx';
import { toIsoWeek, parseCountry } from '../fuel_parser.mjs';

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
