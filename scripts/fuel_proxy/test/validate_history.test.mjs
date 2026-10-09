import { test } from 'node:test';
import assert from 'node:assert/strict';
import { validateHistory, lagWeeks, weekIndex } from '../validate_history.mjs';

const NOW = new Date(Date.UTC(2026, 8, 25)); // jeudi 2026-W39

// Historique synthétique valide : `n` semaines finissant en 2026-W38.
function makeHistory(n, lastIndex = weekIndex('2026-W38')) {
  const out = [];
  for (let i = n - 1; i >= 0; i--) {
    const ms = (lastIndex - i) * 7 * 86400000 + 3 * 86400000; // jeudi de la semaine
    const t = new Date(ms);
    t.setUTCDate(t.getUTCDate() + 4 - (t.getUTCDay() || 7));
    const y = t.getUTCFullYear();
    const w = Math.ceil(((t - Date.UTC(y, 0, 1)) / 86400000 + 1) / 7);
    out.push({ name: `${y}-W${String(w).padStart(2, '0')}`, SP95: 1.8 + (i % 7) / 100, Gazole: 1.7 + (i % 5) / 100 });
  }
  return out;
}

test('weekIndex / lagWeeks : écart correct à cheval sur deux années', () => {
  assert.equal(weekIndex('2026-W01') - weekIndex('2025-W52'), 1);
  assert.equal(weekIndex('2021-W01') - weekIndex('2020-W53'), 1);
  assert.equal(lagWeeks('2026-W38', NOW), 1);
});

test('historique valide → aucune erreur', () => {
  assert.deepEqual(validateHistory(makeHistory(600), { now: NOW }), []);
});

test('trop peu de semaines', () => {
  assert.match(validateHistory(makeHistory(100), { now: NOW }).join(), /minimum/);
});

test('prix non convertis (€/1000 L)', () => {
  const h = makeHistory(600);
  h[300].SP95 = 1812;
  assert.match(validateHistory(h, { now: NOW }).join(), /hors plage/);
});

test('saut hebdomadaire aberrant', () => {
  const h = makeHistory(600);
  h[300].Gazole = 0.9;
  assert.match(validateHistory(h, { now: NOW }).join(), /varie de/);
});

test('ordre / doublon de semaine', () => {
  const h = makeHistory(600);
  h[301].name = h[300].name;
  assert.match(validateHistory(h, { now: NOW }).join(), /ordre invalide/);
});

test('données en retard', () => {
  const h = makeHistory(600, weekIndex('2026-W30'));
  assert.match(validateHistory(h, { now: NOW }).join(), /en retard de 9 semaines/);
});

test('régression par rapport à la version publiée', () => {
  const previous = makeHistory(600);
  const shorter = makeHistory(550);
  assert.match(validateHistory(shorter, { previous, now: NOW }).join(), /régression : 550/);
  assert.deepEqual(validateHistory(shorter, { previous, allowShrink: true, now: NOW }), []);
  const older = makeHistory(600, weekIndex('2026-W37'));
  assert.match(validateHistory(older, { previous, now: NOW }).join(), /dernière semaine 2026-W37/);
});
