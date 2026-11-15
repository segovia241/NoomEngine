#!/usr/bin/env node
// Resultados del validador de equipos de Showdown para comparar con el nativo.
//   node tools/battle/gen_validator_fixtures.js
'use strict';
const fs = require('fs');
const path = require('path');
const PS = path.resolve(path.join(__dirname, '../../../pokemon-showdown'));
const { Teams, TeamValidator, PRNG } = require(path.join(PS, 'dist/sim'));
const out = path.resolve(path.join(__dirname, '../../tests/fixtures/validator.json'));

const CRAFTED = [
	// legal OU
	`Garchomp @ Rocky Helmet\nAbility: Rough Skin\nTera Type: Steel\nEVs: 252 HP / 4 Def / 252 Spe\nJolly Nature\n- Earthquake\n- Dragon Tail\n- Stealth Rock\n- Spikes`,
	// movimiento ilegal + habilidad ilegal
	`Garchomp @ Leftovers\nAbility: Levitate\n- Thunderbolt\n- Earthquake\n- Fly\n- Recover`,
	// especie prohibida en OU
	`Koraidon @ Choice Scarf\nAbility: Orichalcum Pulse\n- Collision Course\n- Flare Blitz\n- U-turn\n- Dragon Claw`,
	// EVs por encima del máximo y nivel ilegal
	`Pikachu @ Light Ball\nAbility: Static\nLevel: 120\nEVs: 252 HP / 252 Atk / 252 Spe\n- Thunderbolt\n- Volt Tackle\n- Iron Tail\n- Quick Attack`,
	// cláusula de especie y de objeto repetido
	`Gholdengo @ Choice Specs\nAbility: Good as Gold\n- Make It Rain\n- Shadow Ball\n- Trick\n- Nasty Plot\n\nGholdengo @ Choice Specs\nAbility: Good as Gold\n- Make It Rain\n- Shadow Ball\n- Trick\n- Recover`,
	// Mega en Gen 9 OU (no permitido) y movimiento Z
	`Charizard @ Charizardite X\nAbility: Blaze\n- Flare Blitz\n- Dragon Claw\n- Roost\n- Earthquake`,
	// Gen 7: Mega legal, Z legal
	`Metagross @ Metagrossite\nAbility: Clear Body\nEVs: 252 Atk / 4 SpD / 252 Spe\nJolly Nature\n- Meteor Mash\n- Zen Headbutt\n- Ice Punch\n- Earthquake\n\nTapu Koko @ Electrium Z\nAbility: Electric Surge\nEVs: 252 SpA / 4 SpD / 252 Spe\nTimid Nature\n- Thunderbolt\n- Dazzling Gleam\n- Hidden Power [Ice]\n- U-turn`,
	// movimiento de evento / huevo
	`Dragonite @ Heavy-Duty Boots\nAbility: Multiscale\n- Extreme Speed\n- Dragon Dance\n- Earthquake\n- Fire Punch`,
	// sin movimientos y objeto inexistente
	`Snorlax @ Banana\nAbility: Thick Fat`,
];

const FORMATS = ['gen9ou', 'gen9ubers', 'gen9uu', 'gen9monotype', 'gen9nationaldex', 'gen9vgc2025regi', 'gen9customgame',
	'gen8ou', 'gen7ou', 'gen6ou', 'gen5ou', 'gen4ou', 'gen3ou', 'gen2ou', 'gen1ou'];

const cases = [];
for (const format of FORMATS) {
	let v;
	try { v = TeamValidator.get(format); } catch { continue; }
	if (!v.format.exists) continue;
	const teams = [...CRAFTED];
	// equipos aleatorios de la generación del formato (casi siempre con problemas en OU)
	const gen = format.slice(3, 4);
	const prng = new PRNG(`${gen},1,2,3`);
	for (let i = 0; i < 3; i++) {
		try { teams.push(Teams.export(Teams.generate(`gen${gen}randombattle`, { seed: prng }))); } catch {}
	}
	for (const text of teams) {
		const team = Teams.import(text);
		const problems = v.validateTeam(JSON.parse(JSON.stringify(team)));
		cases.push({ format, team: text, problems: problems || null });
	}
}
fs.mkdirSync(path.dirname(out), { recursive: true });
fs.writeFileSync(out, JSON.stringify(cases, null, '\t'));
console.log(`${cases.length} casos`);
