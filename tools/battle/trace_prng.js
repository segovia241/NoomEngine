#!/usr/bin/env node
// Repite un fixture en Showdown registrando cada llamada al PRNG (para comparar con el nativo).
//   node tools/battle/trace_prng.js tests/fixtures/battles/singles_001.json [max]
'use strict';
const path = require('path');
const PS = path.resolve(__dirname, '../../../pokemon-showdown');
const { BattleStream, PRNG } = require(path.join(PS, 'dist/sim'));
const fx = require(path.resolve(process.argv[2]));
const max = Number(process.argv[3] || 60);
const orig = PRNG.prototype.random;
let n = 0;
PRNG.prototype.random = function (from, to) {
	const r = orig.call(this, from, to);
	if (n++ < max) {
		const where = new Error().stack.split('\n').slice(2, 5).map(l => l.trim().replace(/^at /, '').replace(/ \(.*$/, '')).join(' < ');
		console.log(`${n}\t${from}\t${to}\t${r}\t${where}`);
	}
	return r;
};
const s = new BattleStream();
for (const l of fx.inputLog) void s.write(l);
