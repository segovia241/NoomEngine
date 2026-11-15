#!/usr/bin/env node
// Firma de los datos de cada mod de Showdown (especies, movimientos, habilidades, objetos,
// naturalezas, tipos) para comprobar que el motor nativo los carga igual (inherit, scripts init...).
//   node tools/battle/gen_dex_fixtures.js  -> tests/fixtures/dex_mods.json
'use strict';
const fs = require('fs');
const path = require('path');
const PS = path.resolve(path.join(__dirname, '../../../pokemon-showdown'));
const { Dex } = require(path.join(PS, 'dist/sim'));
const crypto = require('crypto');
const sig = require('./dex_signature.js');
const out = {};
Dex.includeMods();
for (const mod of Object.keys(Dex.dexes).sort()) {
	const dex = Dex.mod(mod);
	out[mod] = {};
	for (const table of sig.TABLES) {
		const lines = sig.lines(dex, table);
		out[mod][table] = { count: lines.length, md5: crypto.createHash('md5').update(lines.join('\n')).digest('hex') };
	}
}
fs.writeFileSync(path.join(__dirname, '../../tests/fixtures/dex_mods.json'), JSON.stringify(out, null, '\t'));
if (process.argv[2]) {
	// Depuración: firmas completas de un mod/tabla
	const [mod, table] = process.argv[2].split('/');
	console.log(sig.lines(Dex.mod(mod), table).join('\n'));
} else console.log(Object.keys(out).length, 'mods');
