#!/usr/bin/env node
// Genera tests/fixtures/showdown_reference.json con valores calculados por el
// Showdown REAL. Los tests de Godot comparan su implementación contra esto.
//
// Uso: node tools/battle/gen_fixtures.js [ruta/a/pokemon-showdown]
'use strict';
const fs = require('fs');
const path = require('path');

const psPath = path.resolve(process.argv[2] || path.join(__dirname, '../../../pokemon-showdown'));
const { Dex, Battle, PRNG, toID } = require(path.join(psPath, 'dist/sim'));
const dex = Dex.mod('gen9');

// PRNG determinista para elegir casos (no depende de Math.random => reproducible).
const pick = new PRNG('gen5,1234567890abcdef');
const out = {};

// ---- to_id ----
out.to_id = ['Mr. Mime', 'Farfetch’d', 'Type: Null', 'Nidoran♀', 'ABC_123', "  Hi  ", '', 'Ho-Oh', 'Flabébé', '1V1']
	.map(s => [s, toID(s)]);

// ---- Tipos ----
const typeNames = dex.types.all().map(t => t.name);
const statusKeys = ['brn', 'par', 'psn', 'tox', 'powder', 'sandstorm', 'hail', 'trapped', 'prankster', 'frz'];
out.type_names = typeNames;
out.effectiveness = [];
for (const atk of [...typeNames, ...statusKeys]) {
	for (const t1 of typeNames) {
		out.effectiveness.push([atk, [t1], dex.getEffectiveness(atk, [t1]), dex.getImmunity(atk, [t1])]);
		for (const t2 of typeNames) {
			if (t2 <= t1) continue;
			out.effectiveness.push([atk, [t1, t2], dex.getEffectiveness(atk, [t1, t2]), dex.getImmunity(atk, [t1, t2])]);
		}
	}
}

// ---- Naturalezas ----
out.natures = dex.natures.all().map(n => [n.id, n.plus || '', n.minus || '']);

// ---- Stats (Battle real) ----
const species = dex.species.all().filter(s => s.exists && s.gen <= 9 && !s.isNonstandard).map(s => s.id);
const natures = dex.natures.all().map(n => n.id);
out.stats = [];
for (let i = 0; i < 400; i++) {
	const sp = dex.species.get(pick.sample(species));
	const ivs = {}, evs = {};
	let evLeft = 510;
	for (const s of ['hp', 'atk', 'def', 'spa', 'spd', 'spe']) {
		ivs[s] = pick.random(32);
		const ev = Math.min(252, pick.random(253), evLeft);
		evs[s] = ev; evLeft -= ev;
	}
	const level = [1, 5, 50, 100, pick.random(1, 101)][pick.random(5)];
	const nature = pick.sample(natures);
	const set = { name: sp.name, species: sp.name, ability: 'No Ability', item: '', moves: ['tackle'], nature, evs, ivs, level, gender: 'M' };
	const battle = new Battle({ formatid: 'gen9ou', seed: [1, 2, 3, 4],
		p1: { name: 'A', team: [set] }, p2: { name: 'B', team: [{ ...set, species: 'Pikachu', name: 'Pikachu' }] } });
	const mon = battle.p1.pokemon[0];
	const boosts = {};
	const boosted = {};
	for (const s of ['atk', 'def', 'spa', 'spd', 'spe']) {
		boosts[s] = pick.random(-6, 7);
		mon.boosts[s] = boosts[s];
		boosted[s] = mon.getStat(s, false, true);
	}
	out.stats.push({
		species: sp.id, base_stats: sp.baseStats, nature, level, ivs, evs,
		stats: { hp: mon.maxhp, ...mon.storedStats }, boosts, boosted,
	});
}

// ---- modify / chain / trunc ----
const b0 = new Battle({ formatid: 'gen9ou', seed: [1, 2, 3, 4],
	p1: { name: 'A', team: [{ species: 'Pikachu', moves: ['tackle'], ability: 'No Ability' }] },
	p2: { name: 'B', team: [{ species: 'Pikachu', moves: ['tackle'], ability: 'No Ability' }] } });
out.modify = [];
for (let i = 0; i < 300; i++) {
	const value = pick.random(1, 2000);
	const [n, d] = [[3, 2], [4, 3], [1, 2], [5324, 4096], [6144, 4096], [1, 1], [2, 1], [3, 4], [5461, 4096]][pick.random(9)];
	out.modify.push([value, n, d, b0.modify(value, n, d)]);
}
out.chain = [];
for (let i = 0; i < 200; i++) {
	const a = [[3, 2], [4, 3], [1, 2], [5324, 4096], [6144, 4096], 1.5, 0.5, 1][pick.random(8)];
	const b = [[3, 2], [4, 3], [1, 2], [5324, 4096], [6144, 4096], 1.5, 0.5, 2][pick.random(8)];
	out.chain.push([a, b, b0.chain(a, b)]);
}
out.trunc = [[1.9, 0, b0.trunc(1.9)], [-1, 0, b0.trunc(-1)], [0.5, 0, 0], [70000, 16, b0.trunc(70000, 16)], [123456.7, 16, b0.trunc(123456.7, 16)]];

// ---- PRNG ----
out.prng = [];
for (const seed of ['sodium,00000001000000020000000300000004', 'sodium,deadbeef' + '0123456789abcdef01234567', '1,2,3,4', 'gen5,0001000200030004', '65535,65535,65535,65535']) {
	const p = new PRNG(seed);
	const raw = [];
	for (let i = 0; i < 40; i++) raw.push(p.rng.next());
	const q = new PRNG(seed);
	const ints = [];
	for (let i = 0; i < 40; i++) ints.push([q.random(6), q.random(100), q.random(5, 9), q.randomChance(217, 256)]);
	const r = new PRNG(seed);
	const arr = [1, 2, 3, 4, 5, 6, 7, 8];
	r.shuffle(arr);
	const r2 = new PRNG(seed);
	const arr2 = ['a', 'b', 'c', 'd', 'e'];
	r2.shuffle(arr2, 1, 4);
	out.prng.push({ seed, raw, ints, shuffle: arr, shuffle_partial: arr2, seed_after: q.getSeed() });
}

const file = path.resolve(__dirname, '../../tests/fixtures/showdown_reference.json');
fs.mkdirSync(path.dirname(file), { recursive: true });
fs.writeFileSync(file, JSON.stringify(out) + '\n');
console.log('OK', file, (fs.statSync(file).size / 1024).toFixed(0) + ' KB',
	'| tipos', out.effectiveness.length, '| stats', out.stats.length, '| prng', out.prng.length);
