/**
 * seed_fr_from_history.mjs — One-shot : pousse history.json dans KV FUEL:fr
 * À exécuter une fois pour initialiser le KV avec E10/E85/SP98.
 * Ensuite seed_kv.mjs mergera les nouvelles données EU dessus.
 *
 * Usage : node seed_fr_from_history.mjs
 */

import { readFileSync } from 'fs';
import { resolve } from 'path';

const KV_NAMESPACE_ID = 'cf14389095804975b78e3773810005e7';
const CF_ACCOUNT_ID   = '9137c20fb0cb95e78f7c0acf20bab737';
const CF_TOKEN        = process.env.CLOUDFLARE_API_TOKEN;

const HISTORY_PATH = resolve('../../assets/data/history.json');

async function kvPut(key, value) {
  if (CF_TOKEN) {
    const url = `https://api.cloudflare.com/client/v4/accounts/${CF_ACCOUNT_ID}/storage/kv/namespaces/${KV_NAMESPACE_ID}/values/${encodeURIComponent(key)}`;
    const res = await fetch(url, {
      method: 'PUT',
      headers: { 'Authorization': `Bearer ${CF_TOKEN}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(value),
    });
    const json = await res.json();
    if (!json.success) throw new Error(`KV PUT échoué : ${JSON.stringify(json.errors)}`);
  } else {
    const { execSync } = await import('child_process');
    const { writeFileSync, unlinkSync } = await import('fs');
    const { join } = await import('path');
    const { tmpdir } = await import('os');
    const tmpFile = join(tmpdir(), `fuel_kv_fr_init.json`);
    writeFileSync(tmpFile, JSON.stringify(value));
    try {
      execSync(
        `npx wrangler kv key put --remote --namespace-id ${KV_NAMESPACE_ID} "${key}" --path "${tmpFile}"`,
        { stdio: 'inherit', shell: true }
      );
    } finally {
      try { unlinkSync(tmpFile); } catch (_) {}
    }
  }
}

const data = JSON.parse(readFileSync(HISTORY_PATH, 'utf8'));
const last = data.history[data.history.length - 1];
console.log(`📦  history.json : ${data.history.length} semaines, dernière : ${last.name}`);

process.stdout.write(`⬆   KV PUT FUEL:fr… `);
await kvPut('FUEL:fr', data);
console.log(`OK`);
console.log(`\n✅  KV FR initialisé. Lance maintenant seed_kv.mjs pour vérifier le merge.\n`);
