#!/usr/bin/env node
// Todas las especies y formas del Dex en combate: para cada una, un combate en Gen 9 (custom
// game) y otro en su generación de origen, con el estado del Pokémon al entrar (nombre,
// detalles, stats, PS, tipos, habilidad, peso) o el error que da Showdown.
//   node tools/battle/gen_species_fixtures.js  -> tests/fixtures/species_battle.json
// tests/test_battle_species.gd hace lo mismo en el motor nativo y compara.
'use strict';
const fs = require('fs');
const path = require('path');
const PS = path.resolve(path.join(__dirname, '../../../pokemon-showdown'));
const { Battle, Dex } = require(path.join(PS, 'dist/sim'));

function state(format, name) {
	try {
		const dex = Dex.forFormat(Dex.formats.get(format));
		const sp = dex.species.get(name);
		const ab = sp.abilities ? (sp.abilities['0'] || 'No Ability') : 'No Ability';
		const b = new Battle({ formatid: format, seed: [1, 2, 3, 4] });
		b.setPlayer('p1', { name: 'A', team: [{ name: '', species: name, ability: ab, moves: ['tackle'], level: 100, evs: {}, ivs: {}, nature: '', item: '', gender: '' }] });
		b.setPlayer('p2', { name: 'B', team: [{ name: '', species: 'Blissey', ability: 'Natural Cure', moves: ['tackle'], level: 100, evs: {}, ivs: {}, nature: '', item: '', gender: '' }] });
		const p = b.sides[0].pokemon[0];
		return [p.species.name, p.details, p.maxhp, p.storedStats, p.getTypes(), p.ability, p.getWeight(), b.sides[0].active[0] ? 1 : 0];
	} catch (e) {
		return ['ERROR', String(e.message).split('\n')[0]];
	}
}

const out = {};
for (const id of Object.keys(Dex.data.Pokedex).sort()) {
	const sp = Dex.species.get(id);
	const name = sp.name;
	out[id] = { gen9: state('gen9customgame', name) };
	if (sp.gen && sp.gen < 9) {
		const g = Math.max(sp.gen, 1);
		out[id]['gen' + g] = state(`gen${g}customgame`, name);
	}
}
fs.writeFileSync(path.join(__dirname, '../../tests/fixtures/species_battle.json'), JSON.stringify(out));
const errs = Object.values(out).filter(v => Object.values(v).some(s => s[0] === 'ERROR')).length;
console.log(Object.keys(out).length, 'especies;', errs, 'con error en Showdown');
