#!/usr/bin/env node
// Exporta los datos de Gen 9 de Pokémon Showdown a JSON (fuente de tools/battle/build_dex.gd,
// que genera los resources de res://data/dex/).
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
const outDir = path.resolve(__dirname, 'data/gen9');
const { Dex } = require(path.join(psPath, 'dist/sim'));
const dex = Dex.mod('gen9');
fs.mkdirSync(outDir, { recursive: true });

const callbackManifest = { abilities: {}, items: {}, moves: {}, conditions: {}, species: {} };

// Se exportan los datos CRUDOS de data/*.ts (dex.data.<Tabla>), no los objetos ya
// construidos: el simulador transpilado (constructores de Species, DataMove...) calcula
// los campos derivados igual que Showdown, también cuando se edita un resource.
// Las funciones (callbacks) no son serializables: se anotan en callbacks.json y se
// transpilan a GDScript con tools/battle/transpiler/ts2gd.js.
function strip(obj, prefix, cbs) {
	if (Array.isArray(obj)) return obj.map((x, i) => (x && typeof x === 'object') ? strip(x, `${prefix}${i}.`, cbs) : x);
	const out = {};
	for (const [k, v] of Object.entries(obj)) {
		if (v === undefined) continue;
		if (typeof v === 'function') { cbs.push(prefix + k); continue; }
		out[k] = (v && typeof v === 'object') ? strip(v, prefix + k + '.', cbs) : v;
	}
	return out;
}

function exportTable(table, key) {
	const result = {};
	for (const [id, entry] of Object.entries(table)) {
		const cbs = [];
		result[id] = strip(entry, '', cbs);
		if (key && cbs.length) callbackManifest[key][id] = cbs.sort();
	}
	return result;
}

const data = dex.data;
const types = exportTable(data.TypeChart);
const natures = exportTable(data.Natures);
const species = exportTable(data.Pokedex, 'species');
const formatsData = exportTable(data.FormatsData);
const moves = exportTable(data.Moves, 'moves');
const abilities = exportTable(data.Abilities, 'abilities');
const items = exportTable(data.Items, 'items');
const conditions = exportTable(data.Conditions, 'conditions');

const write = (name, d) => {
	fs.writeFileSync(path.join(outDir, name + '.json'), JSON.stringify(d, null, '\t') + '\n');
	console.log(name.padEnd(12), Object.keys(d).length);
};
write('types', types);
write('natures', natures);
write('species', species);
write('formats_data', formatsData);
write('moves', moves);
write('abilities', abilities);
write('items', items);
write('conditions', conditions);
write('callbacks', callbackManifest);

// --- Learnsets crudos (learnset, eventData, encounters, eventOnly...) ---
write('learnsets', exportTable(data.Learnsets));
write('pokemongo', exportTable(data.PokemonGoData));

// --- Nombres de evento válidos: todo manejador declarado en las interfaces de sim/dex-*.ts
// (EventMethods, ConditionData, AbilityEventMethods, ItemData, MoveEventMethods...) más los
// que usan los datos (top-level o de su `condition`).
const keys = new Set();
for (const file of ['sim/dex-conditions.ts', 'sim/dex-abilities.ts', 'sim/dex-items.ts', 'sim/dex-moves.ts', 'sim/dex-species.ts']) {
	const text = fs.readFileSync(path.join(psPath, file), 'utf8');
	for (const m of text.matchAll(/^\s+(on[A-Z][a-zA-Z]*|[a-z][a-zA-Z]*Callback)\??:/gm)) keys.add(m[1]);
}
for (const kind of Object.values(callbackManifest)) {
	for (const names of Object.values(kind)) {
		for (const n of names) if (!n.includes('.') || n.startsWith('condition.')) keys.add(n.replace(/^condition\./, ''));
	}
}
// "onBasePowerPriority" es la prioridad de onBasePower; "onModifyPriority" es un evento.
const isPriorityKey = k => [...['SubOrder', 'Order', 'Priority']].some(sfx => k.endsWith(sfx) && keys.has(k.slice(0, -sfx.length)));
const handlers = [...keys].filter(k => !isPriorityKey(k)).sort();
write('events', handlers);
console.log('Showdown', require(path.join(psPath, 'package.json')).version, '->', outDir);
