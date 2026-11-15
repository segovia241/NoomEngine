#!/usr/bin/env node
// Combates bot contra bot con el RandomPlayerAI y el generador de equipos de Showdown,
// para comparar con el motor nativo (PSBattleRunner + PSRandomPlayerAI + RandomTeams).
//   node tools/battle/gen_ai_fixtures.js [--count 10]
'use strict';
const fs = require('fs');
const path = require('path');
const args = {};
for (let i = 2; i < process.argv.length; i += 2) args[process.argv[i].replace(/^--/, '')] = process.argv[i + 1];
const PS = path.resolve(path.join(__dirname, '../../../pokemon-showdown'));
const { BattleStream, getPlayerStreams, Teams, PRNG } = require(path.join(PS, 'dist/sim'));
const { RandomPlayerAI } = require(path.join(PS, 'dist/sim/tools/random-player-ai'));
const out = path.resolve(path.join(__dirname, '../../tests/fixtures/ai'));
fs.mkdirSync(out, { recursive: true });

async function run(format, i) {
	const seed = `${i},${i + 5},${i + 9},${i + 13}`;
	const prng = new PRNG(seed);
	const teamFormat = format.endsWith('customgame') ? (format.includes('doubles') ? 'gen9randomdoublesbattle' : 'gen9randombattle') : format;
	const t1 = Teams.pack(Teams.generate(teamFormat, { seed: prng }));
	const t2 = Teams.pack(Teams.generate(teamFormat, { seed: prng }));
	const stream = new BattleStream();
	const streams = getPlayerStreams(stream);
	const s1 = `${i + 100},1,2,3`, s2 = `${i + 200},4,5,6`;
	void new RandomPlayerAI(streams.p1, { seed: s1, mega: 0.5 }).start();
	void new RandomPlayerAI(streams.p2, { seed: s2, mega: 0.5 }).start();
	void streams.omniscient.write(`>start ${JSON.stringify({ formatid: format, seed })}\n` +
		`>player p1 ${JSON.stringify({ name: 'Bot 1', team: t1 })}\n>player p2 ${JSON.stringify({ name: 'Bot 2', team: t2 })}`);
	for await (const _ of streams.omniscient) { void _; }
	return { format, seed, ai: { p1: s1, p2: s2 }, teams: [t1, t2], log: stream.battle.log };
}

(async () => {
	const count = Number(args.count || 10);
	const formats = (args.formats || 'gen9customgame,gen9doublescustomgame,gen9randombattle,gen9randomdoublesbattle,gen8randombattle,gen7randombattle,gen6randombattle,gen5randombattle,gen4randombattle,gen3randombattle,gen2randombattle,gen1randombattle').split(',');
	for (const format of formats) {
		for (let i = 1; i <= count; i++) {
			const r = await run(format, i);
			fs.writeFileSync(path.join(out, `${format}_${String(i).padStart(3, '0')}.json`), JSON.stringify(r));
		}
	}
	console.log('ok');
})();
