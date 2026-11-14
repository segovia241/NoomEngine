#!/usr/bin/env node
// Puente Showdown -> Godot. Simula un combate bot-vs-bot con el Showdown REAL y
// escribe el protocolo omnisciente por stdout, una línea JSON por chunk:
//   {"type":"log","text":"|move|p1a: ..."}  /  {"type":"end"}  /  {"type":"error","text":"..."}
//
// Uso: node sim_bridge.js [--ps ruta] [--format gen9randombattle] [--seed 1,2,3,4]
//                         [--p1 "packed team"] [--p2 "packed team"]
//                         [--p1name Nombre] [--p2name Nombre]
//                         [--botmech 0..1]   prob. de que los bots usen mega/Z/dynamax/tera/ultra
//                         [--human p1|p2|p1,p2]   lados controlados por stdin
//
// Lados humanos: emite {"type":"request","side":"p1","request":{...}} y {"type":"error","side":..}
// y acepta por stdin líneas JSON {"side":"p1","choice":"move 1"}.
'use strict';
const path = require('path');

const args = {};
for (let i = 2; i < process.argv.length; i += 2) args[process.argv[i].replace(/^--/, '')] = process.argv[i + 1];

const psPath = path.resolve(args.ps || path.join(__dirname, '../../../pokemon-showdown'));
const { BattleStream, getPlayerStreams, Teams, PRNG } = require(path.join(psPath, 'dist/sim'));
const { RandomPlayerAI } = require(path.join(psPath, 'dist/sim/tools/random-player-ai'));

process.stdout.on('error', () => process.exit(0));
// El RandomPlayerAI de Showdown nunca teracristaliza (su condición `change` solo mira
// mega/ultra/dynamax). Este bot añade Tera con la misma probabilidad `mega`.
class MechBot extends RandomPlayerAI {
	receiveRequest(request) {
		this.lastRequest = request;
		super.receiveRequest(request);
	}
	choose(choice) {
		const req = this.lastRequest;
		if (req && req.active && !req.forceSwitch && this.mega > 0 && this.prng.random() < this.mega) {
			const parts = choice.split(', ');
			const tera = req.active.findIndex((a, i) => a && a.canTerastallize && parts[i] && parts[i].startsWith('move ') &&
				!/ (mega|megax|megay|zmove|ultra|dynamax|terastallize)$/.test(parts[i]));
			if (tera >= 0 && !parts.some(x => /terastallize$/.test(x))) parts[tera] += ' terastallize';
			choice = parts.join(', ');
		}
		return super.choose(choice);
	}
}

const out = (o) => process.stdout.write(JSON.stringify(o) + '\n');

(async () => {
	const format = args.format || 'gen9randombattle';
	const seed = (args.seed || '').trim()
		? args.seed.split(',').map(Number)
		: [0, 1, 2, 3].map(() => Math.floor(Math.random() * 0x10000));
	const prng = new PRNG(seed);
	// Los formatos *customgame no generan equipos: se usan los sets del random de la misma generación.
	const gm = /^gen(\d)(doubles)?customgame$/.exec(format);
	const teamFormat = !gm ? format : (gm[1] === '9' && gm[2] ? 'gen9randomdoublesbattle' : `gen${gm[1]}randombattle`);
	// Equipo: vacío = aleatorio; con '|' = ya empaquetado; si no, export de Showdown (texto).
	const team = (text) => {
		// Teams.generate lee `options.seed` (acepta un PRNG); con otra clave genera con semilla aleatoria.
		if (!text || !text.trim()) return Teams.pack(Teams.generate(teamFormat, { seed: prng }));
		if (text.includes('|')) return text.trim();
		const sets = Teams.import(text);
		if (!sets || !sets.length) throw new Error('Equipo ilegible');
		return Teams.pack(sets);
	};
	const botmech = Number(args.botmech || 0);

	const streams = getPlayerStreams(new BattleStream());
	const human = (args.human || '').split(',').filter(Boolean);
	for (const side of ['p1', 'p2']) {
		if (human.includes(side)) {
			void (async () => {
				for await (const chunk of streams[side]) {
					for (const line of chunk.split('\n')) {
						if (line.startsWith('|request|')) {
							const body = line.slice(9);
							if (body) out({ type: 'request', side, request: JSON.parse(body) });
						} else if (line.startsWith('|error|')) {
							out({ type: 'choice_error', side, text: line.slice(7) });
						}
					}
				}
			})();
		} else {
			const bot = new MechBot(streams[side], { mega: botmech, seed: [side === 'p1' ? 1 : 2, 1, 1, seed[side === 'p1' ? 0 : 1] || 1] });
			void bot.start();
		}
	}
	if (human.length) {
		require('readline').createInterface({ input: process.stdin }).on('line', (l) => {
			try {
				const m = JSON.parse(l);
				if (human.includes(m.side)) void streams[m.side].write(m.choice);
			} catch (e) { out({ type: 'error', text: 'stdin: ' + e.message }); }
		});
	}

	void (async () => {
		for await (const chunk of streams.omniscient) {
			for (const line of chunk.split('\n')) out({ type: 'log', text: line });
		}
		out({ type: 'end' });
		setTimeout(() => process.exit(0), 50);
	})();

	out({ type: 'info', format, seed: seed.join(',') });
	void streams.omniscient.write(
		`>start ${JSON.stringify({ formatid: format, seed })}\n` +
		`>player p1 ${JSON.stringify({ name: args.p1name || 'Bot 1', team: team(args.p1) })}\n` +
		`>player p2 ${JSON.stringify({ name: args.p2name || 'Bot 2', team: team(args.p2) })}`);
})().catch((e) => { out({ type: 'error', text: String(e && e.stack || e) }); process.exit(1); });
