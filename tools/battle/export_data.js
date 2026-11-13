#!/usr/bin/env node
// Exporta los datos de Gen 9 de Pokémon Showdown a JSON para addons/nova_battle.
//
// Uso:  node tools/battle/export_data.js [ruta/a/pokemon-showdown]
// Requisito: Showdown compilado (npm install && node build en su carpeta).
//
// Las funciones (callbacks) no son serializables: se exportan solo como un
// manifiesto (callbacks.json) con los nombres de evento que cada efecto define,
// para saber qué falta portar a GDScript.
'use strict';
const fs = require('fs');
const path = require('path');

const psPath = path.resolve(process.argv[2] || path.join(__dirname, '../../../pokemon-showdown'));
const outDir = path.resolve(__dirname, '../../addons/nova_battle/data/gen9');
const { Dex } = require(path.join(psPath, 'dist/sim'));
const dex = Dex.mod('gen9');
fs.mkdirSync(outDir, { recursive: true });

const callbackManifest = { abilities: {}, items: {}, moves: {}, conditions: {}, species: {} };

/** Copia el objeto sin funciones; registra los nombres de las funciones. */
function strip(obj, drop, prefix = '', cbs = []) {
	const out = {};
	for (const [k, v] of Object.entries(obj)) {
		if (drop.has(k) || v === undefined) continue;
		if (typeof v === 'function') { cbs.push(prefix + k); continue; }
		if (Array.isArray(v)) {
			out[k] = v.map(x => (x && typeof x === 'object') ? strip(x, new Set(), prefix + k + '.', cbs) : x);
		} else if (v && typeof v === 'object') {
			out[k] = strip(v, new Set(), prefix + k + '.', cbs);
		} else {
			out[k] = v;
		}
	}
	return out;
}

const COMMON_DROP = new Set(['fullname', 'exists', 'effectType', 'noCopy', 'affectsFainted', 'sourceEffect', 'unreleasedHidden', 'maleOnlyHidden']);

function exportEffects(list, drop, key) {
	const result = {};
	for (const e of list) {
		if (!e.exists || e.id === '') continue;
		const cbs = [];
		result[e.id] = strip(e, new Set([...COMMON_DROP, ...drop]), '', cbs);
		if (cbs.length) callbackManifest[key][e.id] = cbs.sort();
	}
	return result;
}

// --- Tipos (damageTaken: 0 normal, 1 débil x2, 2 resiste x0.5, 3 inmune) ---
const types = {};
for (const t of dex.types.all()) {
	types[t.id] = { name: t.name, damage_taken: t.damageTaken, hp_ivs: t.HPivs, hp_dvs: t.HPdvs };
}
// --- Naturalezas ---
const natures = {};
for (const n of dex.natures.all()) natures[n.id] = { name: n.name, plus: n.plus || '', minus: n.minus || '' };

const species = exportEffects(dex.species.all().filter(s => s.gen <= 9 && !['CAP', 'Custom'].includes(s.isNonstandard)),
	['spriteid', 'formeOrder', 'cosmeticFormes', 'pokemonGoData', 'isCosmeticForme', 'tier', 'doublesTier', 'natDexTier', 'bst', 'weighthg'], 'species');
const moves = exportEffects(dex.moves.all().filter(m => !['CAP', 'Custom'].includes(m.isNonstandard)),
	['contestType', 'fullname', 'hasSheerForceBoost', 'baseMoveType'], 'moves');
const abilities = exportEffects(dex.abilities.all().filter(a => !['CAP', 'Custom'].includes(a.isNonstandard)), [], 'abilities');
const items = exportEffects(dex.items.all().filter(i => !['CAP', 'Custom'].includes(i.isNonstandard)), ['spritenum'], 'items');

const conditions = {};
for (const id of Object.keys(dex.data.Conditions)) {
	const c = dex.conditions.get(id);
	const cbs = [];
	conditions[id] = strip(c, COMMON_DROP, '', cbs);
	if (cbs.length) callbackManifest.conditions[id] = cbs.sort();
}

const write = (name, data) => {
	fs.writeFileSync(path.join(outDir, name + '.json'), JSON.stringify(data, null, '\t') + '\n');
	console.log(name.padEnd(12), Object.keys(data).length);
};
write('types', types);
write('natures', natures);
write('species', species);
write('moves', moves);
write('abilities', abilities);
write('items', items);
write('conditions', conditions);
write('callbacks', callbackManifest);
console.log('Showdown', require(path.join(psPath, 'package.json')).version, '->', outDir);
