#!/usr/bin/env node
// Genera combates de referencia con el Showdown REAL para las pruebas diferenciales del
// motor nativo: guarda la entrada exacta (inputLog) y el log completo de cada combate.
//   node tools/battle/gen_battle_fixtures.js [--count 20] [--out tests/fixtures/battles]
'use strict';
const fs = require('fs');
const path = require('path');
const args = {};
for (let i = 2; i < process.argv.length; i += 2) args[process.argv[i].replace(/^--/, '')] = process.argv[i + 1];
const PS = path.resolve(args.ps || path.join(__dirname, '../../../pokemon-showdown'));
const { BattleStream, getPlayerStreams, Teams, PRNG, Dex } = require(path.join(PS, 'dist/sim'));
const { RandomPlayerAI } = require(path.join(PS, 'dist/sim/tools/random-player-ai'));
const out = path.resolve(args.out || path.join(__dirname, '../../tests/fixtures/battles'));
const count = Number(args.count || 20);
fs.mkdirSync(out, { recursive: true });

// Elecciones tal como las envían los jugadores (el inputLog de Showdown guarda la versión
// normalizada, que no siempre se puede volver a reproducir).
let recorded = [];

class MechBot extends RandomPlayerAI {
	receiveRequest(request) { this.lastRequest = request; super.receiveRequest(request); }
	// La IA aleatoria no conoce algunas reglas especiales (p. ej. 9 for 9): si su elección
	// es inválida, pide la elección por defecto (también queda grabada y el nativo la repite).
	receiveError(error) {
		if (error.message.startsWith('[Invalid choice]') && !this.retried) {
			this.retried = true;
			recorded.push(`>${this.side} default`);
			this.stream.write('default');
			return;
		}
		this.retried = false;
		super.receiveError(error);
	}
	choose(choice) {
		this.retried = false;
		choice = this.decorate(choice);
		recorded.push(`>${this.side} ${choice}`);
		return super.choose(choice);
	}
	decorate(choice) {
		const req = this.lastRequest;
		if (req && req.active && !req.forceSwitch && this.mega > 0 && this.prng.random() < this.mega) {
			const parts = choice.split(', ');
			const i = req.active.findIndex((a, k) => a && a.canTerastallize && parts[k] && parts[k].startsWith('move ') &&
				!/ (mega|megax|megay|zmove|ultra|dynamax|terastallize)$/.test(parts[k]));
			if (i >= 0 && !parts.some(x => /terastallize$/.test(x))) parts[i] += ' terastallize';
			choice = parts.join(', ');
		}
		return choice;
	}
}

// Equipos fijos para mecánicas poco frecuentes en equipos aleatorios.
const SPECIAL_TEAMS = {
	ultra: `Necrozma-Dusk-Mane @ Ultranecrozium Z
Ability: Prism Armor
- Sunsteel Strike
- Photon Geyser
- Earthquake
- Swords Dance

Rayquaza @ Life Orb
Ability: Air Lock
- Dragon Ascent
- Extreme Speed
- Earthquake
- Swords Dance

Groudon @ Red Orb
Ability: Drought
- Precipice Blades
- Fire Punch
- Stone Edge
- Swords Dance

Kyogre @ Blue Orb
Ability: Drizzle
- Origin Pulse
- Ice Beam
- Thunder
- Calm Mind`,
	gmax: `Charizard @ Life Orb
Ability: Blaze
Gigantamax: Yes
- Fire Blast
- Air Slash
- Focus Blast
- Roost

Urshifu-Rapid-Strike @ Choice Band
Ability: Unseen Fist
Gigantamax: Yes
- Surging Strikes
- Close Combat
- U-turn
- Aqua Jet

Gengar @ Focus Sash
Ability: Cursed Body
Gigantamax: Yes
- Shadow Ball
- Sludge Bomb
- Focus Blast
- Will-O-Wisp`,
};

async function run(format, teamFormat, seedNum) {
	const seed = `${seedNum},${seedNum * 7 + 1},${seedNum * 13 + 2},${seedNum * 31 + 3}`;
	const prng = new PRNG(seed);
	const stream = new BattleStream();
	const streams = getPlayerStreams(stream);
	const p1 = new MechBot(streams.p1, { mega: SPECIAL_TEAMS[teamFormat] ? 0.9 : 0.5, seed: `${seedNum + 100},1,1,1` });
	const p2 = new MechBot(streams.p2, { mega: 0.5, seed: `${seedNum + 200},2,2,2` });
	p1.side = 'p1'; p2.side = 'p2';
	recorded = [];
	void p1.start(); void p2.start();
	const t1 = SPECIAL_TEAMS[teamFormat] ? Teams.pack(Teams.import(SPECIAL_TEAMS[teamFormat])) : Teams.pack(Teams.generate(teamFormat, { seed: prng }));
	const t2 = SPECIAL_TEAMS[teamFormat] ? Teams.pack(Teams.generate(format.startsWith('gen8') ? 'gen8randombattle' : 'gen7randombattle', { seed: prng })) : Teams.pack(Teams.generate(teamFormat, { seed: prng }));
	const head = [`>start ${JSON.stringify({ formatid: format, seed })}`,
		`>player p1 ${JSON.stringify({ name: 'Bot 1', team: t1 })}`, `>player p2 ${JSON.stringify({ name: 'Bot 2', team: t2 })}`];
	void streams.omniscient.write(head.join('\n'));
	for await (const _ of streams.omniscient) { void _; }
	const battle = stream.battle;
	const inputLog = [...head, ...recorded];
	// Comprobación: la entrada grabada reproduce exactamente el mismo combate en Showdown,
	// y se anotan las entradas que Showdown rechaza (el nativo debe rechazar las mismas).
	const replay = new BattleStream();
	const rejected = [];
	let cur = -1;
	const origPush = replay.pushMessage.bind(replay);
	replay.pushMessage = (type, data) => {
		if (type === 'sideupdate' && data.includes('|error|') && !rejected.includes(cur)) rejected.push(cur);
		origPush(type, data);
	};
	for (let i = 0; i < inputLog.length; i++) { cur = i; replay._writeLines(inputLog[i]); }
	const strip = log => log.filter(l => !l.startsWith('|t:|')).join('\n');
	if (strip(replay.battle.log) !== strip(battle.log)) throw new Error(`El fixture ${format} ${seed} no se reproduce igual en Showdown`);
	return { format, seed, inputLog, rejected, log: battle.log, turns: battle.turn, winner: battle.winner };
}

// Formatos que generan sus propios equipos (random battles de todos los mods, factory,
// hackmons, Super Staff Bros, FFA y multi de 4 jugadores...): el equipo lo crea el propio
// combate a partir de la semilla de cada jugador, así que el nativo también lo genera.
async function runFormat(format, seedNum, teamFormat) {
	const seed = `${seedNum},${seedNum * 7 + 1},${seedNum * 13 + 2},${seedNum * 31 + 3}`;
	const f = Dex.formats.get(format);
	const players = ['multi', 'freeforall'].includes(f.gameType) ? ['p1', 'p2', 'p3', 'p4'] : ['p1', 'p2'];
	const stream = new BattleStream();
	const streams = getPlayerStreams(stream);
	recorded = [];
	const prng = new PRNG(seed);
	const head = [`>start ${JSON.stringify({ formatid: format, seed })}`];
	players.forEach((side, k) => {
		const bot = new MechBot(streams[side], { mega: 0.5, seed: `${seedNum + 100 * (k + 1)},${k + 1},${k + 1},${k + 1}` });
		bot.side = side;
		void bot.start();
		const opts = { name: `Bot ${k + 1}` };
		if (teamFormat) opts.team = Teams.pack(Teams.generate(teamFormat, { seed: prng }));
		else opts.seed = `${seedNum * 3 + k},${k + 5},${seedNum + 11},${k * 17 + 1}`;
		head.push(`>player ${side} ${JSON.stringify(opts)}`);
	});
	void streams.omniscient.write(head.join('\n'));
	for await (const _ of streams.omniscient) { void _; }
	const battle = stream.battle;
	const inputLog = [...head, ...recorded];
	const replay = new BattleStream();
	const rejected = [];
	let cur = -1;
	const origPush = replay.pushMessage.bind(replay);
	replay.pushMessage = (type, data) => {
		if (type === 'sideupdate' && data.includes('|error|') && !rejected.includes(cur)) rejected.push(cur);
		origPush(type, data);
	};
	for (let i = 0; i < inputLog.length; i++) { cur = i; replay._writeLines(inputLog[i]); }
	const strip = log => log.filter(l => !l.startsWith('|t:|')).join('\n');
	if (strip(replay.battle.log) !== strip(battle.log)) throw new Error(`El fixture ${format} ${seed} no se reproduce igual en Showdown`);
	return { format, seed, inputLog, rejected, log: battle.log, turns: battle.turn, winner: battle.winner };
}

// Formatos de mods de reglas (sin generador propio): se juegan con equipos aleatorios de gen 9.
const RULE_MOD_FORMATS = ['gen9mixandmega', 'gen9mixandmegadoubles', 'gen9pokebilities', 'gen9pokebilitiesaaa', 'gen9sharedpower',
	'gen9biomechmons', 'gen9fullpotential', 'gen9linked', 'gen9partnersincrime', 'gen9passiveaggressive', 'gen9pokemoves',
	'gen9sharingiscaring', 'gen9teraoverride', 'gen9thecardgame', 'gen9trademarked', 'gen9resetmons', 'gen9championsou',
	'gen9championsdoubles', 'gen9vgc2023regc', 'gen1japaneseou', 'gen1stadiumou', 'gen2stadiumou', 'gen3orrecolosseum', 'gen3adv200',
	'gen5bw1ou', 'gen4platinumou', 'gen8bdspou', 'gen7letsgoou', 'gen8vgc2020', 'gen7vgc2017', 'gen6vgc2014', 'gen3frlgou'];

// Tipos de combate: nombre -> [formato, generador de equipos].
const KINDS = {
	singles: ['gen9customgame', 'gen9randombattle'],
	doubles: ['gen9doublescustomgame', 'gen9randomdoublesbattle'],
	gen8: ['gen8customgame', 'gen8randombattle'],             // Dynamax / Gigamax
	gen8doubles: ['gen8doublescustomgame', 'gen8randombattle'],
	gen7: ['gen7customgame', 'gen7randombattle'],             // Mega, Z, Ultra Burst
	gen7doubles: ['gen7doublescustomgame', 'gen7randombattle'],
	gen6: ['gen6customgame', 'gen6randombattle'],
	gen5: ['gen5customgame', 'gen5randombattle'],
	gen4: ['gen4customgame', 'gen4randombattle'],
	gen3: ['gen3customgame', 'gen3randombattle'],
	gen2: ['gen2customgame', 'gen2randombattle'],
	gen1: ['gen1customgame', 'gen1randombattle'],
	ultra: ['gen7customgame', 'ultra'],                       // Ultra Burst, Mega Rayquaza, Primal
	ultradoubles: ['gen7doublescustomgame', 'ultra'],
	gmax: ['gen8customgame', 'gmax'],                         // Gigamax
};

const TEAM_FOR_MOD = { gen1jpn: 'gen1randombattle', gen1stadium: 'gen1randombattle', gen2stadium2: 'gen2randombattle',
	gen3colosseum: 'gen3randombattle', gen3rs: 'gen3randombattle', gen3frlg: 'gen3randombattle', gen4pt: 'gen4randombattle',
	gen5bw1: 'gen5randombattle', gen6xy: 'gen6randombattle', gen7sm: 'gen7randombattle', gen7letsgo: 'gen7letsgorandombattle',
	gen8bdsp: 'gen8bdsprandombattle', gen8dlc1: 'gen8randombattle', champions: 'gen9championsrandombattle' };

(async () => {
	if (args.formats) {
		// --formats random | rules | id1,id2
		let list;
		if (args.formats === 'random') list = Dex.formats.all().filter(f => f.team && f.effectType === 'Format').map(f => f.id);
		else if (args.formats === 'rules') list = RULE_MOD_FORMATS.filter(id => Dex.formats.get(id).exists);
		else list = args.formats.split(',');
		for (const id of list) {
			const f = Dex.formats.get(id);
			const teamFormat = f.team ? null : (TEAM_FOR_MOD[f.mod] || `gen${f.gen}randombattle`);
			for (let i = 1; i <= count; i++) {
				let r;
				try {
					r = await runFormat(id, i, teamFormat);
				} catch (e) {
					// p. ej. Random Roulette: elige sus equipos con PRNG.generateSeed() (no reproducible)
					process.stdout.write(`${id} ${i}: OMITIDO (${e.message})\n`);
					break;
				}
				fs.writeFileSync(path.join(out, `fmt_${id}_${String(i).padStart(3, '0')}.json`), JSON.stringify(r));
				process.stdout.write(`${id} ${i}: ${r.turns} turnos, ${r.log.length} líneas\n`);
			}
		}
		return;
	}
	const kinds = (args.kinds || 'singles,doubles').split(',');
	for (const name of kinds) {
		const [format, teamFormat] = KINDS[name];
		for (let i = 1; i <= count; i++) {
			const r = await run(format, teamFormat, i);
			fs.writeFileSync(path.join(out, `${name}_${String(i).padStart(3, '0')}.json`), JSON.stringify(r));
			process.stdout.write(`${name} ${i}: ${r.turns} turnos, ${r.log.length} líneas\n`);
		}
	}
})();
