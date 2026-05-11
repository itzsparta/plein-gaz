// push_asset_to_kv.mjs — pousse history.json directement vers KV FUEL:fr
// Usage : node push_asset_to_kv.mjs

import { readFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, resolve } from 'path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ASSET_PATH = resolve(__dirname, '../../assets/data/history.json');
const KV_NAMESPACE_ID = 'cf14389095804975b78e3773810005e7';
const CF_ACCOUNT_ID   = '9137c20fb0cb95e78f7c0acf20bab737';
const CF_TOKEN = process.env.CLOUDFLARE_API_TOKEN;

async function kvPutApi(key, value) {
  const url = `https://api.cloudflare.com/client/v4/accounts/${CF_ACCOUNT_ID}/storage/kv/namespaces/${KV_NAMESPACE_ID}/values/${encodeURIComponent(key)}`;
  const res = await fetch(url, {
    method: 'PUT',
    headers: { 'Authorization': `Bearer ${CF_TOKEN}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(value),
  });
  const json = await res.json();
  if (!json.success) throw new Error(`KV PUT échoué : ${JSON.stringify(json.errors)}`);
}

async function kvPutWrangler(key, value) {
  const { execSync } = await import('child_process');
  const { writeFileSync, unlinkSync } = await import('fs');
  const { join } = await import('path');
  const { tmpdir } = await import('os');
  const tmpFile = join(tmpdir(), `kv_push_${key.replace(/[^a-z0-9]/gi, '_')}.json`);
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

const data = JSON.parse(readFileSync(ASSET_PATH, 'utf8'));
const withE10 = data.history.filter(e => e.E10).length;
console.log(`📦  history.json : ${data.history.length} semaines, ${withE10} avec E10`);

process.stdout.write(`⬆   KV PUT FUEL:fr… `);
if (CF_TOKEN) {
  await kvPutApi('FUEL:fr', data);
} else {
  await kvPutWrangler('FUEL:fr', data);
}
console.log(`OK`);
