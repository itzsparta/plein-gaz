/**
 * fuel_proxy — Cloudflare Worker
 *
 * Rôle : télécharger le fichier Excel de l'EU Weekly Oil Bulletin,
 * le parser et retourner un JSON au format attendu par l'app Flutter.
 *
 * Format de réponse :
 *   { "history": [{"name":"2024-W01","Gazole":1.821,"SP95":1.912,...},...] }
 *
 * ── Déploiement ──────────────────────────────────────────────────────────────
 *   1. Installer Wrangler : npm install -g wrangler
 *   2. Se connecter :       wrangler login
 *   3. Déployer :           wrangler deploy   (depuis ce dossier)
 *   4. Copier l'URL obtenue dans lib/services/fuel_history_api.dart
 *      → constante kFuelHistoryWorkerUrl
 *
 * ── Mise à jour de l'URL source ──────────────────────────────────────────────
 *   L'EU Commission publie l'Excel chaque semaine. L'URL change légèrement.
 *   1. Aller sur : https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en
 *   2. Copier le lien de téléchargement de l'Excel "History"
 *   3. Remplacer EU_BULLETIN_URL ci-dessous et re-déployer.
 *
 * ── Cache ─────────────────────────────────────────────────────────────────────
 *   - Edge cache Cloudflare : 24h (Cache-Control)
 *   - Cache API côté Worker : 24h supplémentaires sur les objets parsés
 */

import * as XLSX from 'xlsx';

// Cache edge : 24h
const CACHE_TTL_SECONDS = 86400;

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, OPTIONS',
  'Content-Type': 'application/json; charset=utf-8',
};

// ── Structure de l'Excel EU Oil Bulletin (édition 2024+) ─────────────────────
// Feuille unique "Prices with taxes" :
//   Row 0 : codes colonnes (CTR, FR_price_with_tax_euro95, …)
//   Row 1 : noms carburants (Euro-super 95, Gas oil automobile, …)
//   Row 2 : unités (Date, null, 1000 l, …)
//   Row 3+ : données — col 0 = date ISO, puis blocs de 7 col par pays :
//             [CTR_CODE, euro95, diesel, heatingOil, fuelOil1, fuelOil2, LPG]
//   Prix en €/1000 L → diviser par 1000.

const SUPPORTED_COUNTRIES = ['fr', 'be', 'de', 'lu', 'it', 'es'];

// Code CTR dans l'Excel pour chaque pays app (Suisse hors UE — non disponible)
const COUNTRY_CTR_CODES = {
  fr: 'FR_',
  be: 'BE_',
  de: 'DE_',
  lu: 'LU_',
  it: 'IT_',
  es: 'ES_',
};

// Offsets relatifs dans chaque bloc pays (0 = CTR_CODE)
const FUEL_OFFSETS = {
  SP95:   1,  // Euro-super 95
  Gazole: 2,  // Gas oil automobile
};

// ─────────────────────────────────────────────────────────────────────────────

export default {
  async fetch(request, env, ctx) {
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    const url = new URL(request.url);

    // ── Route: /plaque (Recherche véhicule) ──────────────────────────────
    if (url.pathname === '/plaque' || url.pathname.startsWith('/plaque')) {
      const plate = url.searchParams.get('plate');
      if (!plate) return jsonError(400, 'Plaque manquante');

      const normalized = plate.toUpperCase().replace(/[^A-Z0-9]/g, '');
      if (normalized.length < 2) return jsonError(400, 'Plaque invalide');

      // 1. Cache KV — une plaque est looked-up une seule fois à vie
      const kv = env.PLAQUE_CACHE;
      if (kv) {
        const cached = await kv.get(normalized, { type: 'json' });
        if (cached) return jsonResponse(cached, 'cache');
      }

      let result = null;

      // 2. API officielle si le token est configuré (wrangler secret put PLAQUE_TOKEN)
      if (env.PLAQUE_TOKEN) {
        result = await lookupApiOfficielle(normalized, env.PLAQUE_TOKEN);
      }

      // 3. Fallback scraping (best-effort, souvent bloqué)
      if (!result) {
        result = await lookupScraper(normalized);
      }

      if (!result) {
        return jsonError(404, 'Véhicule non trouvé — configurez PLAQUE_TOKEN pour de meilleurs résultats');
      }

      // Stocker en KV indéfiniment (une plaque ne change pas de véhicule)
      if (kv) {
        ctx.waitUntil(kv.put(normalized, JSON.stringify(result)));
      }

      return jsonResponse(result, result._source ?? 'lookup');
    }

    // ── Route: / (Historique carburant - défaut) ─────────────────────────
    const country = (url.searchParams.get('country') || 'fr').toLowerCase();
    if (!SUPPORTED_COUNTRIES.includes(country)) {
      return jsonError(400, `Pays non supporté : ${country}. Disponibles : ${SUPPORTED_COUNTRIES.join(', ')}`);
    }

    // ── 1. KV cache (parsé par le script seed) ───────────────────────────
    const kv = env.PLAQUE_CACHE;
    if (kv) {
      const kvData = await kv.get(`FUEL:${country}`, { type: 'json' });
      if (kvData) {
        const response = jsonResponse(kvData, 'kv-cache');
        response.headers.set('Cache-Control', `public, max-age=${CACHE_TTL_SECONDS}`);
        return response;
      }
    }

    // ── 2. Edge cache (fallback si KV vide) ──────────────────────────────
    const cacheKey = new Request(`https://fuel-history-cache/${country}`, { method: 'GET' });
    const edgeCache = caches.default;
    const edgeCached = await edgeCache.match(cacheKey);
    if (edgeCached) return edgeCached;

    // ── 3. Parse live (peut échouer sur plan gratuit — seeder KV d'abord) ─
    try {
      const historyJson = await fetchAndParse(country);
      if (kv) ctx.waitUntil(kv.put(`FUEL:${country}`, JSON.stringify(historyJson)));
      const response = jsonResponse(historyJson, 'EU Weekly Oil Bulletin');
      response.headers.set('Cache-Control', `public, max-age=${CACHE_TTL_SECONDS}`);
      ctx.waitUntil(edgeCache.put(cacheKey, response.clone()));
      return response;
    } catch (err) {
      console.error(`[fuel_proxy] ${country}: ${err.message}`);
      return jsonError(503, `Données indisponibles — re-déployer le seed KV. (${err.message})`);
    }
  },
};

// ─────────────────────────────────────────────────────────────────────────────
// Plate Lookup Providers
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// API officielle SIV (nécessite un token — voir README)
// ─────────────────────────────────────────────────────────────────────────────

/**
 * Appelle l'API apiplaqueimmatriculation.com avec le token configuré
 * dans les secrets Cloudflare (wrangler secret put PLAQUE_TOKEN).
 *
 * Format de réponse attendu :
 *   { marque, modele, version, carburant, co2, puissance_din, conso_urb, conso_mix, ... }
 *
 * Pour obtenir un token gratuit (10 req/jour) :
 *   → https://www.apiplaqueimmatriculation.com/
 *   → Créer un compte, copier le token
 *   → wrangler secret put PLAQUE_TOKEN
 */
async function lookupApiOfficielle(plate, token) {
  try {
    // Formater la plaque avec tirets pour les APIs SIV (format XX-NNN-XX)
    const formatted = _formatPlateForApi(plate);

    // Cascade : essayer plusieurs fournisseurs avec le même token
    const providers = [
      () => callApiPlaqueImmat(formatted, token),
      () => callImmatriculationApi(formatted, token),
    ];

    for (const call of providers) {
      const result = await call();
      if (result) return result;
    }
    return null;
  } catch (e) { return null; }
}

async function callApiPlaqueImmat(plate, token) {
  // https://www.apiplaqueimmatriculation.com/
  // Format: GET /?immat={plate}&token={token}
  try {
    const url = `https://api.apiplaqueimmatriculation.com/?immat=${encodeURIComponent(plate)}&token=${token}`;
    const res = await fetch(url, {
      headers: { 'Accept': 'application/json', 'User-Agent': 'carbu-simul-app/1.0' },
    });
    if (!res.ok) return null;
    const data = await res.json();

    // Vérifier que c'est bien une réponse véhicule (pas le JSON de version)
    if (!data.marque && !data.make && !data.brand) return null;

    const marque = (data.marque ?? data.make ?? data.brand ?? '').toUpperCase();
    const modele = data.modele ?? data.model ?? data.range ?? '';
    const version = data.version ?? data.commercialName ?? data.label ?? null;
    const energie = data.carburant ?? data.energy ?? data.fuel ?? '';
    const co2 = data.co2 ?? data.co2_mixte ?? null;
    const puissance = data.puissance_din ?? data.puissance ?? data.hp ?? null;
    const conso = data.conso_mix ?? data.conso ?? null;

    if (!marque || !modele) return null;

    return {
      marque: marque.trim(),
      modele: _toTitleCase(modele.trim()),
      version: version?.trim() ?? null,
      fuel: _mapEnergy(energie),
      conso: typeof conso === 'number' ? conso : null,
      co2: typeof co2 === 'number' ? Math.round(co2) : null,
      puissance: typeof puissance === 'number' ? Math.round(puissance) : null,
      vin: data.vin ?? null,
    };
  } catch (e) { return null; }
}

async function callImmatriculationApi(plate, token) {
  // https://www.immatriculationapi.com/
  // Format: GET /api.php?immat={plate}&token={token}&json=1
  try {
    const url = `https://www.immatriculationapi.com/api.php?immat=${encodeURIComponent(plate)}&token=${token}&json=1`;
    const res = await fetch(url, {
      headers: { 'Accept': 'application/json', 'User-Agent': 'carbu-simul-app/1.0' },
    });
    if (!res.ok) return null;
    const data = await res.json();
    if (!data.marque && !data.make) return null;

    return {
      marque: (data.marque ?? '').toUpperCase().trim(),
      modele: _toTitleCase(data.modele ?? data.model ?? ''),
      version: data.version ?? null,
      fuel: _mapEnergy(data.carburant ?? data.energie ?? ''),
      conso: data.conso_mixte ? parseFloat(data.conso_mixte) : null,
      co2: data.co2 ? parseInt(data.co2, 10) : null,
      puissance: data.puissance ? parseInt(data.puissance, 10) : null,
      vin: null,
    };
  } catch (e) { return null; }
}

/** Reformate ABCDE123 → AB-123-DE ou AB123CD → AB-123-CD */
function _formatPlateForApi(plate) {
  // Système d'immatriculation actuel (SIV, depuis 2009) : AA-123-BB
  const sivMatch = plate.match(/^([A-Z]{2})(\d{3})([A-Z]{2})$/);
  if (sivMatch) return `${sivMatch[1]}-${sivMatch[2]}-${sivMatch[3]}`;
  // Ancien système : 1234 AB 75
  const oldMatch = plate.match(/^(\d{1,4})([A-Z]{1,3})(\d{2,3})$/);
  if (oldMatch) return `${oldMatch[1]} ${oldMatch[2]} ${oldMatch[3]}`;
  return plate;
}

// ─────────────────────────────────────────────────────────────────────────────
// Scraping fallback (best-effort)
// ─────────────────────────────────────────────────────────────────────────────

async function lookupScraper(plate) {
  // Cascade séquentielle : Oscaro → Mister-Auto → Autoviza
  // On s'arrête dès le premier résultat valide pour économiser les ressources.
  const scrapers = [scrapeOscaro, scrapeMisterAuto, scrapeAutoviza];
  for (const scraper of scrapers) {
    try {
      const result = await scraper(plate);
      if (result) return result;
    } catch (_) { /* passer au suivant */ }
  }
  return null;
}

const BROWSER_HEADERS = {
  'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
  'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
  'Accept-Language': 'fr-FR,fr;q=0.9,en;q=0.5',
  'Accept-Encoding': 'gzip, deflate, br',
  'Cache-Control': 'no-cache',
  'Pragma': 'no-cache',
  'Sec-Fetch-Dest': 'document',
  'Sec-Fetch-Mode': 'navigate',
  'Sec-Fetch-Site': 'none',
  'Upgrade-Insecure-Requests': '1',
};

// ─────────────────────────────────────────────────────────────────────────────
// Scraper 1 : Oscaro (primaire)
// ─────────────────────────────────────────────────────────────────────────────

async function scrapeOscaro(plate) {
  try {
    // Oscaro accepte la plaque brute (sans tirets) dans l'URL
    const url = `https://www.oscaro.com/vehicule/immatriculation/${plate}`;
    const res = await fetch(url, { headers: BROWSER_HEADERS });
    if (!res.ok) return null;
    const html = await res.text();

    // Stratégie 1 : état Nuxt/Vue embarqué dans window.__NUXT__
    //   La clé vehicle contient { make, model, energy, … }
    const nuxtMatch = html.match(/window\.__NUXT__\s*=\s*(\{[\s\S]*?})\s*;?\s*<\/script>/);
    if (nuxtMatch) {
      try {
        const nuxt = JSON.parse(nuxtMatch[1]);
        // Cherche récursivement une clé "vehicle" ou "car"
        const v = _deepFind(nuxt, ['vehicle', 'car', 'vehicule']);
        if (v && v.make) {
          return _buildResult(v.make, v.model ?? v.range ?? '', v.version ?? v.label ?? '', v.energy ?? v.fuel ?? '');
        }
      } catch (_) { /* JSON malformé */ }
    }

    // Stratégie 2 : JSON-LD <script type="application/ld+json">
    const ldMatches = [...html.matchAll(/<script[^>]+type="application\/ld\+json"[^>]*>([\s\S]*?)<\/script>/gi)];
    for (const m of ldMatches) {
      try {
        const ld = JSON.parse(m[1]);
        // Oscaro peut exposer un Product ou un BreadcrumbList avec le nom véhicule
        if (ld['@type'] === 'Car' || ld['@type'] === 'Vehicle') {
          return _buildResult(ld.brand?.name ?? '', ld.model ?? '', ld.name ?? '', ld.fuelType ?? '');
        }
      } catch (_) { /* continue */ }
    }

    // Stratégie 3 : data-attributes courants sur Oscaro
    const brandM = html.match(/data-vehicle-make="([^"]+)"/i)
                ?? html.match(/data-brand="([^"]+)"/i);
    const modelM = html.match(/data-vehicle-model="([^"]+)"/i)
                ?? html.match(/data-model="([^"]+)"/i);
    const energyM = html.match(/data-vehicle-energy="([^"]+)"/i)
                 ?? html.match(/data-energy="([^"]+)"/i);
    const versionM = html.match(/data-vehicle-version="([^"]+)"/i)
                  ?? html.match(/data-version="([^"]+)"/i);
    if (brandM && modelM) {
      return _buildResult(brandM[1], modelM[1], versionM?.[1] ?? '', energyM?.[1] ?? '');
    }

    // Stratégie 4 : balise <title> ou <h1> contenant le véhicule
    //   Oscaro : "<title>Pièces pour RENAULT CLIO IV 1.5 dCi 90ch - Oscaro</title>"
    const titleM = html.match(/<title>[^<]*(?:pour|for)\s+([A-Z][^<|–-]{5,60}?)\s*[-–|]/i)
                ?? html.match(/<h1[^>]*class="[^"]*(?:vehicle|vehicule|car)[^"]*"[^>]*>([^<]+)<\/h1>/i);
    if (titleM) return _parseVehicleName(titleM[1]);

    // Stratégie 5 : meta og:title
    const ogM = html.match(/<meta[^>]+property="og:title"[^>]+content="([^"]+)"/i)
             ?? html.match(/<meta[^>]+content="([^"]+)"[^>]+property="og:title"/i);
    if (ogM && ogM[1].length < 80) return _parseVehicleName(ogM[1]);

    return null;
  } catch (e) { return null; }
}

// ─────────────────────────────────────────────────────────────────────────────
// Scraper 2 : Mister-Auto (secondaire)
// ─────────────────────────────────────────────────────────────────────────────

async function scrapeMisterAuto(plate) {
  try {
    // URL réelle de Mister-Auto pour la recherche par immatriculation
    const url = `https://www.mister-auto.com/vehicule/immatriculation/${plate}/`;
    const res = await fetch(url, { headers: BROWSER_HEADERS });
    if (!res.ok) return null;
    const html = await res.text();

    // Stratégie 1 : JSON hydration (window.__STORE__ ou vehicleData)
    const storeM = html.match(/window\.__(?:STORE|VEHICLE_DATA|INITIAL_STATE)__\s*=\s*(\{[\s\S]*?})\s*;?\s*<\/script>/);
    if (storeM) {
      try {
        const store = JSON.parse(storeM[1]);
        const v = _deepFind(store, ['vehicle', 'car', 'vehicule', 'currentVehicle']);
        if (v?.make ?? v?.brand) {
          return _buildResult(v.make ?? v.brand, v.model ?? v.range ?? '', v.version ?? '', v.energy ?? v.fuel ?? '');
        }
      } catch (_) { /* JSON malformé */ }
    }

    // Stratégie 2 : meta og:title
    const ogM = html.match(/<meta[^>]+property="og:title"[^>]+content="([^"]+)"/i)
             ?? html.match(/<meta[^>]+content="([^"]+)"[^>]+property="og:title"/i);
    if (ogM && !ogM[1].toLowerCase().includes('mister-auto') && ogM[1].length < 80) {
      return _parseVehicleName(ogM[1]);
    }

    // Stratégie 3 : sélecteurs CSS typiques Mister-Auto
    const cssM = html.match(/class="[^"]*(?:vehicle__name|garage-vehicle__title|car-title)[^"]*"[^>]*>([^<]+)</i);
    if (cssM) return _parseVehicleName(cssM[1]);

    // Stratégie 4 : <title>
    const titleM = html.match(/<title>([A-Z][^<|–]{5,70}?)(?:\s*[-–|]|\s*pour)/i);
    if (titleM) return _parseVehicleName(titleM[1]);

    return null;
  } catch (e) { return null; }
}

// ─────────────────────────────────────────────────────────────────────────────
// Scraper 3 : Autoviza (fallback)
// ─────────────────────────────────────────────────────────────────────────────

async function scrapeAutoviza(plate) {
  try {
    // Autoviza est rendu côté serveur et a une structure HTML stable
    const url = `https://www.autoviza.com/immatriculation/?plate=${plate}`;
    const res = await fetch(url, { headers: BROWSER_HEADERS });
    if (!res.ok) return null;
    const html = await res.text();

    // Structure connue d'Autoviza :
    //   <div class="vehicle-header__title">RENAULT CLIO IV 1.5 dCi 90ch</div>
    const m = html.match(/class="[^"]*vehicle-header__title[^"]*"[^>]*>\s*([^<]+)/i)
           ?? html.match(/class="[^"]*vehicle-title[^"]*"[^>]*>\s*([^<]+)/i)
           ?? html.match(/class="[^"]*car-name[^"]*"[^>]*>\s*([^<]+)/i);
    if (m) return _parseVehicleName(m[1]);

    // Fallback og:title
    const ogM = html.match(/<meta[^>]+property="og:title"[^>]+content="([^"]+)"/i)
             ?? html.match(/<meta[^>]+content="([^"]+)"[^>]+property="og:title"/i);
    if (ogM && ogM[1].length < 80) return _parseVehicleName(ogM[1]);

    return null;
  } catch (e) { return null; }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

/**
 * Cherche récursivement une valeur dont la clé est dans `keys` dans un objet JSON.
 * S'arrête à la première trouvée ou à une profondeur max de 6.
 */
function _deepFind(obj, keys, depth = 0) {
  if (!obj || typeof obj !== 'object' || depth > 6) return null;
  for (const k of keys) {
    if (k in obj && obj[k] && typeof obj[k] === 'object') return obj[k];
  }
  for (const val of Object.values(obj)) {
    const found = _deepFind(val, keys, depth + 1);
    if (found) return found;
  }
  return null;
}

/**
 * Construit un VehicleLookupResult depuis les champs déstructurés (brand, model, etc.)
 * retournés par un JSON embarqué.
 */
function _buildResult(make, model, version, energyRaw) {
  if (!make || !model) return null;
  return {
    marque: make.toUpperCase().trim(),
    modele: _toTitleCase(model.trim()),
    version: version?.trim() || null,
    fuel: _mapEnergy(energyRaw),
    conso: null,
    co2: null,
    puissance: _extractPower(version),
    vin: null,
  };
}

/**
 * Parse une chaîne brute "RENAULT CLIO IV 1.5 dCi 90ch" en objet structuré.
 * Gère les marques multi-mots connues et extrait la puissance.
 */
function _parseVehicleName(raw) {
  if (!raw) return null;
  const str = raw.trim().replace(/\s+/g, ' ');

  // Marques multi-mots (ordre important : plus longs d'abord)
  const MULTI_WORD_BRANDS = [
    'ALFA ROMEO', 'LAND ROVER', 'ASTON MARTIN', 'ROLLS ROYCE',
    'MERCEDES BENZ', 'MERCEDES-BENZ', 'DS AUTOMOBILES',
  ];
  let marque = '';
  let rest = str;
  for (const brand of MULTI_WORD_BRANDS) {
    if (str.toUpperCase().startsWith(brand)) {
      marque = brand.replace('-', ' ');
      rest = str.slice(brand.length).trim();
      break;
    }
  }
  if (!marque) {
    const parts = str.split(' ');
    if (parts.length < 2) return null;
    marque = parts[0].toUpperCase();
    rest = parts.slice(1).join(' ');
  }

  // Premier mot du reste = modèle, le reste = version
  const [modelRaw, ...versionParts] = rest.split(' ');
  const modele = _toTitleCase(modelRaw);
  const version = versionParts.join(' ').trim() || null;

  return {
    marque,
    modele,
    version,
    fuel: _mapEnergy(str),
    conso: null,
    co2: null,
    puissance: _extractPower(str),
    vin: null,
  };
}

/** Extrait la puissance en ch depuis une chaîne de version. */
function _extractPower(str) {
  if (!str) return null;
  const m = str.match(/(\d{2,3})\s*(?:ch|cv|hp|kw)\b/i);
  return m ? parseInt(m[1], 10) : null;
}

/** Met en title case (première lettre majuscule, reste minuscule). */
function _toTitleCase(str) {
  if (!str) return '';
  return str.charAt(0).toUpperCase() + str.slice(1).toLowerCase();
}

/** Mappe un libellé énergie brut (SIV, site e-commerce, JSON) vers les carburants de l'app. */
function _mapEnergy(raw) {
  if (!raw) return 'SP95';
  const s = raw.toUpperCase();
  if (s.includes('GAZOLE') || s.includes('DIESEL') || s.includes('GASOIL')
      || s.includes(' GO ') || s.includes('DCI') || s.includes('HDI')
      || s.includes('TDI') || s.includes('BLUEHDI') || s.includes('CDTI')) {
    return 'Gazole';
  }
  if (s.includes('ELECTR') || s.includes('EV') || s.includes('BEV')
      || s.match(/\be-\w/)) {
    return 'Électrique';
  }
  if (s.includes('GPL') || s.includes('LPG') || s.includes('GNV') || s.includes('CNG')) {
    return 'GPL';
  }
  if (s.includes('E85') || s.includes('ETHANOL') || s.includes('FLEXFUEL')) {
    return 'E85';
  }
  if (s.includes('HYBRIDE') || s.includes('HYBRID') || s.includes('PHEV')
      || s.includes('E-TECH')) {
    return 'SP95-E10';
  }
  return 'SP95';
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

function jsonResponse(data, source) {
  const res = new Response(JSON.stringify(data), {
    status: 200,
    headers: { ...CORS_HEADERS, 'X-Data-Source': source },
  });
  return res;
}

// ─────────────────────────────────────────────────────────────────────────────
// Fetch + parse de l'Excel EU (chemin de secours si KV vide)
// Note : nécessite un plan Workers Paid (CPU > 10ms pour xlsx sur 4 MB).
// En production, utiliser le script seed_kv.mjs pour pré-populer le KV.
// ─────────────────────────────────────────────────────────────────────────────

// URL stable du fichier historique (document UUID Drupal — mis à jour sans changer l'UUID).
// Si cette URL cesse de fonctionner, mettre à jour l'UUID depuis :
//   https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en
const EU_BULLETIN_HISTORY_URL =
  'https://energy.ec.europa.eu/document/download/906e60ca-8b6a-44e7-8589-652854d2fd3f_en' +
  '?filename=Weekly_Oil_Bulletin_Prices_History_maticni_4web.xlsx';

async function fetchAndParse(country) {
  const ctrCode = COUNTRY_CTR_CODES[country];
  if (!ctrCode) throw new Error(`Pays non supporté pour le parsing live : ${country}`);

  const res = await fetch(EU_BULLETIN_HISTORY_URL, {
    headers: {
      'User-Agent': 'fuel-history-proxy/1.0 (Cloudflare Worker)',
      'Accept': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet, */*',
    },
    cf: { cacheTtl: CACHE_TTL_SECONDS },
  });
  if (!res.ok) throw new Error(`EU Commission a répondu ${res.status} ${res.statusText}`);

  const buffer = await res.arrayBuffer();
  const workbook = XLSX.read(buffer, { type: 'array', cellDates: true });

  const sheet = workbook.Sheets['Prices with taxes'];
  if (!sheet) throw new Error('Feuille "Prices with taxes" introuvable dans l\'Excel');

  const rows = XLSX.utils.sheet_to_json(sheet, { header: 1, raw: true });
  if (rows.length < 4) throw new Error('Feuille trop courte');

  // Trouver la colonne CTR du pays depuis la première ligne de données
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
  if (history.length === 0) throw new Error(`Aucune donnée parsée pour ${ctrCode}`);
  return { history };
}

/** Convertit une date Excel (Date JS ou numéro de série) en "YYYY-Www". */
function toIsoWeek(raw) {
  let d;
  if (raw instanceof Date) {
    d = raw;
  } else if (typeof raw === 'number') {
    // Numéro de série Excel (jours depuis 1900-01-01)
    d = new Date(Math.round((raw - 25569) * 86400 * 1000));
  } else if (typeof raw === 'string') {
    d = new Date(raw);
  } else {
    return null;
  }
  if (isNaN(d.getTime())) return null;

  // Calcul du numéro de semaine ISO-8601
  const tmp = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
  tmp.setUTCDate(tmp.getUTCDate() + 4 - (tmp.getUTCDay() || 7));
  const yearStart = new Date(Date.UTC(tmp.getUTCFullYear(), 0, 1));
  const week = Math.ceil(((tmp - yearStart) / 86400000 + 1) / 7);
  return `${tmp.getUTCFullYear()}-W${String(week).padStart(2, '0')}`;
}

function jsonError(status, message) {
  return new Response(JSON.stringify({ error: message }), {
    status,
    headers: CORS_HEADERS,
  });
}
