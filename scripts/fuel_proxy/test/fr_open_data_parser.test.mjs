import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseFrOpenData } from '../fr_open_data_parser.mjs';

const XML_SAMPLE = `<pdv_liste>
<pdv id="1" cp="75001">
<prix nom="E10" id="5" maj="2024-01-08T10:00:00" valeur="1.899"/>
<prix nom="SP98" id="6" maj="2024-01-08T10:00:00" valeur="2.012"/>
<prix nom="E85" id="3" maj="2024-01-08T10:00:00" valeur="0.890"/>
<prix nom="Gazole" id="1" maj="2024-01-08T10:00:00" valeur="1.821"/>
</pdv>
<pdv id="2" cp="75002">
<prix nom="E10" id="5" maj="2024-01-08T14:00:00" valeur="1.919"/>
<prix nom="SP98" id="6" maj="2024-01-08T14:00:00" valeur="2.032"/>
</pdv>
</pdv_liste>`;

test('parseFrOpenData: retourne Map avec moyennes hebdo correctes', () => {
  // 2024-01-08 → 2024-W02
  const result = parseFrOpenData(XML_SAMPLE);
  assert.ok(result instanceof Map);
  const week = result.get('2024-W02');
  assert.ok(week, 'semaine 2024-W02 doit être présente');
  // E10 : (1.899 + 1.919) / 2 = 1.909
  assert.equal(week.E10, 1.909);
  // SP98 : (2.012 + 2.032) / 2 = 2.022
  assert.equal(week.SP98, 2.022);
  // E85 : 0.890 (une seule valeur)
  assert.equal(week.E85, 0.890);
});

test('parseFrOpenData: Gazole et GPLc sont ignorés', () => {
  const result = parseFrOpenData(XML_SAMPLE);
  const week = result.get('2024-W02');
  assert.equal(week.Gazole, undefined);
  assert.equal(week.GPLc, undefined);
});

test('parseFrOpenData: XML vide → Map vide', () => {
  const result = parseFrOpenData('<pdv_liste></pdv_liste>');
  assert.equal(result.size, 0);
});

test('parseFrOpenData: prix <= 0 ignorés', () => {
  const xml = `<pdv_liste>
<pdv id="1"><prix nom="E10" id="5" maj="2024-01-08T10:00:00" valeur="0"/></pdv>
<pdv id="2"><prix nom="E10" id="5" maj="2024-01-08T10:00:00" valeur="-1"/></pdv>
</pdv_liste>`;
  const result = parseFrOpenData(xml);
  assert.equal(result.size, 0);
});
