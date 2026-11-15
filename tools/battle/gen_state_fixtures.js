#!/usr/bin/env node
// Estado serializado de combates a mitad (State.serializeBattle de Showdown) para probar que
// el motor nativo los carga y continúa igual (guardar/cargar partida en mitad de un combate).
//   node tools/battle/gen_state_fixtures.js
'use strict';
const fs = require('fs');
const path = require('path');
const PS = path.resolve(path.join(__dirname, '../../../pokemon-showdown'));
const { BattleStream } = require(path.join(PS, 'dist/sim'));
const { State } = require(path.join(PS, 'dist/sim/state'));
const src = path.resolve(path.join(__dirname, '../../tests/fixtures/battles'));
const out = path.resolve(path.join(__dirname, '../../tests/fixtures/state'));
fs.mkdirSync(out, { recursive: true });
const pick = ['singles_001', 'singles_002', 'doubles_001', 'doubles_002', 'gen8_001', 'gen7_002', 'ultra_001', 'gen4_001', 'gen1_001'];
for (const name of pick) {
	const fx = require(path.join(src, name + '.json'));
	const cut = Math.floor(fx.inputLog.length / 2);
	const s = new BattleStream();
	for (let i = 0; i < cut; i++) s._writeLines(fx.inputLog[i]);
	const state = State.serializeBattle(s.battle);
	fs.writeFileSync(path.join(out, name + '.json'), JSON.stringify({ name, cut, state, inputLog: fx.inputLog, rejected: fx.rejected, log: fx.log }));
}
console.log('ok');
