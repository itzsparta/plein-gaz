// check_worker.mjs — vérifie, après le seed, ce que le Worker sert vraiment.
//
// Pour chaque pays de dist/ : le Worker doit répondre 200, un historique
// valide, et la même dernière semaine que dist/. Réessaie pendant ~2 min
// (propagation du KV entre points de présence Cloudflare, jusqu'à 60 s).
//
// Usage : node check_worker.mjs [url]

import { readFileSync, readdirSync, appendFileSync } from 'fs';
import { join, resolve, dirname } from 'path';
import { fileURLToPath } from 'url';
import { validateHistory } from './validate_history.mjs';

const WORKER_URL = process.argv[2] ?? 'https://fuel-history.example.workers.dev';
const DIST_DIR = resolve(dirname(fileURLToPath(import.meta.url)), 'dist');
const ATTEMPTS = 5;
const DELAY_MS = 30000;

const countries = readdirSync(DIST_DIR).filter(f => f.endsWith('.json')).map(f => f.replace(/\.json$/, ''));

const failures = [];
for (const country of countries) {
  const expected = JSON.parse(readFileSync(join(DIST_DIR, `${country}.json`), 'utf8')).history.at(-1).name;
  let problems = [];
  for (let attempt = 1; attempt <= ATTEMPTS; attempt++) {
    problems = await check(country, expected);
    if (problems.length === 0) break;
    if (attempt < ATTEMPTS) await new Promise(r => setTimeout(r, DELAY_MS));
  }
  if (problems.length) {
    console.error(`❌  ${country.toUpperCase()} : ${problems.join(' ; ')}`);
    failures.push(`${country.toUpperCase()} : ${problems.join(' ; ')}`);
  } else {
    console.log(`✅  ${country.toUpperCase()} : Worker à jour (${expected})`);
  }
}

if (process.env.GITHUB_STEP_SUMMARY) {
  appendFileSync(process.env.GITHUB_STEP_SUMMARY,
    `### Worker\n${failures.length ? failures.map(f => `- ❌ ${f}`).join('\n') : '- ✅ toutes les réponses sont à jour'}\n`);
}
if (failures.length) process.exit(1);

async function check(country, expectedLast) {
  let res;
  try {
    res = await fetch(`${WORKER_URL}?country=${country}`, { headers: { 'Cache-Control': 'no-cache' } });
  } catch (e) {
    return [`réseau : ${e.message}`];
  }
  if (res.status !== 200) return [`HTTP ${res.status}`];
  let body;
  try { body = await res.json(); } catch { return ['JSON invalide']; }
  const problems = validateHistory(body.history);
  const last = body.history?.at(-1)?.name;
  if (last !== expectedLast) problems.push(`dernière semaine ${last}, attendue ${expectedLast}`);
  return problems.slice(0, 5);
}
