// validate_history.mjs — garde-fous appliqués avant toute écriture (asset ou KV).
// Un historique invalide ne doit jamais remplacer un historique valide.

import { toIsoWeek } from './fuel_parser.mjs';

const FUELS = ['SP95', 'Gazole', 'E10', 'SP98', 'E85'];
const WEEK_RE = /^\d{4}-W(0[1-9]|[1-4]\d|5[0-3])$/;

export const LIMITS = {
  minWeeks: 500,          // l'historique EU remonte à 2005 (~1080 semaines)
  minPrice: 0.3,          // €/L — en dessous : erreur d'unité ou valeur parasite
  maxPrice: 4,            // €/L — au-dessus : prix en €/1000 L non convertis
  maxWeeklyJump: 0.35,    // record observé : E85 −29 % fin 2022 (fin de la remise)
  maxLagWeeks: 3,         // bulletin du lundi + jours fériés (Noël, Pâques)
};

/** Numéro de semaine absolu, pour mesurer un écart entre deux labels. */
export function weekIndex(name) {
  const [y, w] = name.split('-W').map(Number);
  // Lundi de la semaine 1 = lundi de la semaine contenant le 4 janvier.
  const jan4 = Date.UTC(y, 0, 4);
  const monday1 = jan4 - (((new Date(jan4).getUTCDay() || 7) - 1) * 86400000);
  return Math.round((monday1 + (w - 1) * 7 * 86400000) / (7 * 86400000));
}

/** Nombre de semaines entre la dernière semaine publiée et la semaine en cours. */
export function lagWeeks(lastWeek, now = new Date()) {
  return weekIndex(toIsoWeek(now.toISOString())) - weekIndex(lastWeek);
}

/**
 * Retourne la liste des problèmes (vide si l'historique est valide).
 * `previous` (optionnel) : historique actuellement publié, pour interdire
 * une régression (perte de semaines ou recul de la dernière semaine).
 * `allowShrink` : tolère la perte de semaines (purge volontaire de doublons).
 */
export function validateHistory(history, { previous, allowShrink = false, now = new Date() } = {}) {
  const errors = [];
  if (!Array.isArray(history)) return ['history absent ou pas un tableau'];
  if (history.length < LIMITS.minWeeks) {
    errors.push(`${history.length} semaines seulement (minimum ${LIMITS.minWeeks})`);
  }

  for (let i = 0; i < history.length; i++) {
    const e = history[i];
    if (!WEEK_RE.test(e?.name ?? '')) {
      errors.push(`label invalide à l'index ${i} : ${JSON.stringify(e?.name)}`);
      continue;
    }
    if (e.SP95 == null && e.Gazole == null) errors.push(`${e.name} : ni SP95 ni Gazole`);
    for (const f of FUELS) {
      const v = e[f];
      if (v == null) continue;
      if (typeof v !== 'number' || !(v >= LIMITS.minPrice && v <= LIMITS.maxPrice)) {
        errors.push(`${e.name} : ${f} = ${v} hors plage [${LIMITS.minPrice}, ${LIMITS.maxPrice}]`);
      }
    }
    if (i === 0) continue;

    const prev = history[i - 1];
    if (!(prev.name < e.name)) errors.push(`ordre invalide : ${prev.name} puis ${e.name}`);
    for (const f of FUELS) {
      const a = prev[f], b = e[f];
      if (typeof a !== 'number' || typeof b !== 'number') continue;
      const jump = Math.abs(b - a) / a;
      if (jump > LIMITS.maxWeeklyJump) {
        errors.push(`${e.name} : ${f} varie de ${(jump * 100).toFixed(0)} % (${a} → ${b})`);
      }
    }
  }

  const last = history.at(-1)?.name;
  if (last && WEEK_RE.test(last)) {
    const lag = lagWeeks(last, now);
    if (lag > LIMITS.maxLagWeeks) errors.push(`dernière semaine ${last} en retard de ${lag} semaines`);
    if (lag < 0) errors.push(`dernière semaine ${last} dans le futur`);
  }

  if (previous?.length) {
    const prevLast = previous.at(-1).name;
    if (last < prevLast) errors.push(`régression : dernière semaine ${last} < ${prevLast} publiée`);
    if (!allowShrink && history.length < previous.length * 0.98) {
      errors.push(`régression : ${history.length} semaines contre ${previous.length} publiées`);
    }
  }
  return errors;
}

/** Lève une erreur lisible si l'historique est invalide. */
export function assertValidHistory(label, history, opts) {
  const errors = validateHistory(history, opts);
  if (errors.length) {
    const shown = errors.slice(0, 10).map(e => `  - ${e}`).join('\n');
    const more = errors.length > 10 ? `\n  … et ${errors.length - 10} autres` : '';
    throw new Error(`${label} invalide :\n${shown}${more}`);
  }
}
