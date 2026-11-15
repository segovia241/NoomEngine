#!/usr/bin/env node
// Comparación COMPLETA del Dex (todas las entradas, todos los campos, presencia de cada
// callback) entre Showdown y el motor nativo, para el mod base y todos los mods.
// La misma forma canónica está en tests/test_battle_dex_full.gd (debe coincidir).
//   node tools/battle/dex_full.js                 -> tests/fixtures/dex_full.json (hash por mod/tabla)
//   node tools/battle/dex_full.js --dump FILE     -> hash por entrada (para localizar diferencias)
//   node tools/battle/dex_full.js --show mod/table/id  -> forma canónica de una entrada
'use strict';
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const PS = path.resolve(path.join(__dirname, '../../../pokemon-showdown'));
const { Dex } = require(path.join(PS, 'dist/sim'));

const TABLES = ['species', 'moves', 'abilities', 'items', 'conditions', 'natures', 'types', 'learnsets', 'formatsdata'];

function num(n) {
	if (Number.isInteger(n)) return String(n);
	if (!isFinite(n)) return n > 0 ? 'Infinity' : (n < 0 ? '-Infinity' : 'NaN');
	return String(Math.round(n * 1e6) / 1e6);
}
function str(s) {
	return '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"') + '"';
}
function canon(v, depth = 0) {
	if (depth > 12) return '<deep>';
	if (v === undefined) return undefined;
	if (v === null) return 'null';
	if (typeof v === 'function') return '<fn>';
	if (typeof v === 'number') return num(v);
	if (typeof v === 'boolean') return v ? 'true' : 'false';
	if (typeof v === 'string') return str(v);
	if (Array.isArray(v)) return '[' + v.map(x => { const c = canon(x, depth + 1); return c === undefined ? 'null' : c; }).join(',') + ']';
	if (v instanceof Set) return 'Set' + canon([...v].sort(), depth + 1);
	if (v instanceof Map) return 'Map' + canon(Object.fromEntries([...v.entries()]), depth + 1);
	const keys = Object.keys(v).sort();
	const parts = [];
	for (const k of keys) {
		const c = canon(v[k], depth + 1);
		if (c !== undefined) parts.push(str(k) + ':' + c);
	}
	return '{' + parts.join(',') + '}';
}

function entries(dex, table) {
	const d = dex.data;
	switch (table) {
	case 'species': return Object.keys(d.Pokedex).map(id => [id, dex.species.get(id)]);
	case 'moves': return Object.keys(d.Moves).map(id => [id, dex.moves.get(id)]);
	case 'abilities': return Object.keys(d.Abilities).map(id => [id, dex.abilities.get(id)]);
	case 'items': return Object.keys(d.Items).map(id => [id, dex.items.get(id)]);
	case 'conditions': return Object.keys(d.Conditions).map(id => [id, dex.conditions.get(id)]);
	case 'natures': return Object.keys(d.Natures).map(id => [id, dex.natures.get(id)]);
	case 'types': return Object.keys(d.TypeChart).map(id => [id, dex.types.get(id)]);
	case 'learnsets': return Object.keys(d.Learnsets || {}).map(id => [id, d.Learnsets[id]]);
	case 'formatsdata': return Object.keys(d.FormatsData || {}).map(id => [id, d.FormatsData[id]]);
	}
}

/** Resolución de nombres: alias, formas (otherFormes/cosmeticFormes/formeOrder) y mecánicas. */
function names(dex) {
	const out = [];
	const add = (k, v) => out.push(k + '=' + v);
	for (const a of Object.keys(dex.data.Aliases || {}).sort()) {
		const r = ['species', 'moves', 'abilities', 'items'].map(t => {
			const e = dex[t].get(a);
			return e && e.exists ? e.id : '-';
		});
		add('alias:' + a, r.join('/'));
	}
	for (const id of Object.keys(dex.data.Pokedex).sort()) {
		const s = dex.species.get(id);
		for (const f of [...(s.otherFormes || []), ...(s.cosmeticFormes || []), ...(s.formeOrder || [])]) {
			const e = dex.species.get(f);
			add('forme:' + id + ':' + f, e.exists ? e.id + '|' + e.name + '|' + e.forme : '-');
		}
	}
	for (const id of Object.keys(dex.data.Items).sort()) {
		const it = dex.items.get(id);
		if (it.megaStone) for (const k of Object.keys(it.megaStone)) add('mega:' + id + ':' + k, dex.species.get(it.megaStone[k]).id || '-');
		if (it.zMoveFrom) add('z:' + id, dex.moves.get(it.zMove).id + '<' + dex.moves.get(it.zMoveFrom).id);
	}
	return out;
}

function hash(s) { return crypto.createHash('md5').update(s).digest('hex'); }

function mods() {
	Dex.includeMods();
	return Object.keys(Dex.dexes).sort();
}

const args = process.argv.slice(2);
if (args[0] === '--show') {
	const [mod, table, id] = args[1].split('/');
	mods();
	const dex = Dex.mod(mod);
	if (table === 'names') console.log(names(dex).filter(l => l.includes(id)).join('\n'));
	else console.log(canon(entries(dex, table).find(e => e[0] === id)[1]));
	process.exit(0);
}
const dump = args[0] === '--dump' ? args[1] : null;
const out = {};
const per = {};
for (const mod of mods()) {
	const dex = Dex.mod(mod);
	out[mod] = {};
	per[mod] = {};
	for (const table of [...TABLES, 'names']) {
		const lines = table === 'names' ? names(dex) : entries(dex, table).map(([id, e]) => id + '=' + hash(canon(e) || 'undefined')).sort();
		if (table === 'names') lines.sort();
		out[mod][table] = { count: lines.length, md5: hash(lines.join('\n')) };
		if (dump) per[mod][table] = table === 'names' ? lines : Object.fromEntries(lines.map(l => [l.slice(0, l.indexOf('=')), l.slice(l.indexOf('=') + 1)]));
	}
}
if (dump) fs.writeFileSync(dump, JSON.stringify(per));
else fs.writeFileSync(path.join(__dirname, '../../tests/fixtures/dex_full.json'), JSON.stringify(out, null, '\t'));
console.log(Object.keys(out).length, 'mods');
