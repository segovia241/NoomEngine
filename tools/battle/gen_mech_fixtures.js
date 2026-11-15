#!/usr/bin/env node
// Combates de referencia de las mecánicas especiales con TODAS sus variantes del Dex:
// cada megapiedra (y Mega Rayquaza), Regresión Primigenia, cada cristal Z (de tipo, con un
// movimiento de daño y otro de estado, y exclusivo), Ultraexplosión, cada forma Gigamax,
// Dinamax normal y cada teratipo (más Ogerpon y Terapagos).
// P1 usa la mecánica en el primer turno; después ambos lados eligen "default".
//   node tools/battle/gen_mech_fixtures.js  -> tests/fixtures/battles/mech_*.json
// test_battle_native los reproduce en el motor nativo y compara el log línea a línea.
'use strict';
const fs = require('fs');
const path = require('path');
const PS = path.resolve(path.join(__dirname, '../../../pokemon-showdown'));
const { BattleStream, Teams, Dex } = require(path.join(PS, 'dist/sim'));
const OUT = path.join(__dirname, '../../tests/fixtures/battles');

const FOE = {
	7: 'Blissey\nAbility: Natural Cure\n- Soft-Boiled\n- Seismic Toss\n- Toxic\n- Protect',
	8: 'Blissey\nAbility: Natural Cure\n- Soft-Boiled\n- Seismic Toss\n- Toxic\n- Protect',
	9: 'Blissey\nAbility: Natural Cure\n- Soft-Boiled\n- Seismic Toss\n- Toxic\n- Protect',
};

/** Un movimiento de ese tipo que exista en la generación. */
function moveOfType(dex, type, status = false) {
	for (const m of dex.moves.all()) {
		if (m.type !== type || m.isZ || m.isMax || m.isNonstandard === 'Future' || m.gen > dex.gen) continue;
		if (status ? m.category !== 'Status' : (m.category === 'Status' || !m.basePower || m.basePower > 150)) continue;
		if (m.flags.charge || m.flags.recharge || m.selfdestruct || m.ohko || m.multihit || m.id.startsWith('hiddenpower')) continue;
		if (status && !(m.zMove && (m.zMove.effect || m.zMove.boost))) continue;
		return m.name;
	}
	return null;
}

function ability(dex, species) {
	const s = dex.species.get(species);
	return s.abilities['0'] || 'No Ability';
}

function run(format, seed, p1Team, choice, marker) {
	const stream = new BattleStream();
	const inputs = [
		`>start ${JSON.stringify({ formatid: format, seed })}`,
		`>player p1 ${JSON.stringify({ name: 'P1', team: Teams.pack(Teams.import(p1Team)) })}`,
		`>player p2 ${JSON.stringify({ name: 'P2', team: Teams.pack(Teams.import(FOE[Dex.formats.get(format).gen] || FOE[9])) })}`,
	];
	let errored = false;
	stream.pushMessage = (type, data) => { if (type === 'sideupdate' && data.includes('|error|')) errored = true; };
	for (const l of inputs) stream._writeLines(l);
	const battle = stream.battle;
	let used = false;
	for (let step = 0; step < 40 && !battle.ended && battle.turn <= 4; step++) {
		let progressed = false;
		for (const side of battle.sides) {
			if (battle.ended) break;
			const rq = side.activeRequest;
			if (!rq || rq.wait || side.isChoiceDone()) continue;
			let c = 'default';
			if (side.id === 'p1' && !used && rq.active && !rq.forceSwitch && !rq.teamPreview) {
				c = choice;
				used = true;
			}
			errored = false;
			const line = `>${side.id} ${c}`;
			stream._writeLines(line);
			inputs.push(line);
			if (errored) {
				return { error: `Showdown rechazó "${c}"` };
			}
			progressed = true;
		}
		if (!progressed) break;
	}
	const log = battle.log;
	if (marker && !log.some(l => marker.test(l))) return { error: `no aparece ${marker}` };
	return { format, seed, inputLog: inputs, rejected: [], log, turns: battle.turn, winner: battle.winner };
}

const cases = [];
const add = (kind, id, format, team, choice, marker) => cases.push({ kind, id, format, team, choice, marker });

// --- Mega Evolución y Regresión Primigenia ---
for (const it of Dex.items.all()) {
	if (!it.megaStone) continue;
	for (const base of Object.keys(it.megaStone)) {
		const mega = Dex.species.get(it.megaStone[base]);
		// Las megas nuevas (Legends Z-A) solo existen en los formatos Champions.
		const format = it.isNonstandard === 'Future' ? 'gen9championscustomgame' : (mega.gen >= 9 ? 'gen9customgame' : 'gen7customgame');
		const dex = Dex.forFormat(Dex.formats.get(format));
		const team = `${base} @ ${it.name}\nAbility: ${ability(dex, base)}\n- Tackle\n- Protect`;
		add('mega', it.id + (Object.keys(it.megaStone).length > 1 ? '_' + Dex.toID(base) : ''), format, team, 'move 1 mega', /^\|-mega\|/);
	}
}
add('mega', 'rayquaza', 'gen7customgame', 'Rayquaza\nAbility: Air Lock\n- Dragon Ascent\n- Protect', 'move 1 mega', /^\|-mega\|/);
add('primal', 'groudon', 'gen7customgame', 'Groudon @ Red Orb\nAbility: Drought\n- Tackle', 'move 1', /^\|-primal\|/);
add('primal', 'kyogre', 'gen7customgame', 'Kyogre @ Blue Orb\nAbility: Drizzle\n- Tackle', 'move 1', /^\|-primal\|/);

// --- Movimientos Z y Ultraexplosión ---
{
	const dex = Dex.forFormat(Dex.formats.get('gen7customgame'));
	for (const it of dex.items.all()) {
		if (!it.zMove || it.gen > 7) continue;
		if (it.zMoveFrom) {
			const user = it.itemUser[0];
			add('z', it.id, 'gen7customgame', `${user} @ ${it.name}\nAbility: ${ability(dex, user)}\n- ${it.zMoveFrom}\n- Protect`, 'move 1 zmove', /^\|-zpower\|/);
		} else if (it.zMoveType) {
			const dmg = moveOfType(dex, it.zMoveType);
			if (dmg) add('z', it.id, 'gen7customgame', `Mew @ ${it.name}\nAbility: Synchronize\n- ${dmg}\n- Protect`, 'move 1 zmove', /^\|-zpower\|/);
			const st = moveOfType(dex, it.zMoveType, true);
			if (st) add('z', it.id + '_status', 'gen7customgame', `Mew @ ${it.name}\nAbility: Synchronize\n- ${st}\n- Protect`, 'move 1 zmove', /^\|-zpower\|/);
		}
	}
	add('ultra', 'duskmane', 'gen7customgame', 'Necrozma-Dusk-Mane @ Ultranecrozium Z\nAbility: Prism Armor\n- Photon Geyser\n- Sunsteel Strike', 'move 1 ultra', /^\|-burst\|/);
	add('ultra', 'dawnwings', 'gen7customgame', 'Necrozma-Dawn-Wings @ Ultranecrozium Z\nAbility: Prism Armor\n- Photon Geyser\n- Moongeist Beam', 'move 1 ultra', /^\|-burst\|/);
}

// --- Dinamax y Gigamax ---
{
	const dex = Dex.forFormat(Dex.formats.get('gen8customgame'));
	for (const s of dex.species.all()) {
		if (!s.canGigantamax || s.isNonstandard === 'Future') continue;
		const type = dex.moves.get(s.canGigantamax).type;
		const mv = moveOfType(dex, type);
		add('gmax', s.id, 'gen8customgame', `${s.name}\nAbility: ${ability(dex, s.name)}\nGigantamax: Yes\n- ${mv}\n- Protect`, 'move 1 dynamax', /\|Dynamax\|Gmax/);
	}
	add('dynamax', 'garchomp', 'gen8customgame', 'Garchomp\nAbility: Rough Skin\n- Earthquake\n- Swords Dance', 'move 1 dynamax', /\|-start\|.*\|Dynamax/);
	add('dynamax', 'garchomp_status', 'gen8customgame', 'Garchomp\nAbility: Rough Skin\n- Swords Dance\n- Earthquake', 'move 1 dynamax', /\|-start\|.*\|Dynamax/);
}

// --- Teracristalización ---
for (const t of Dex.types.all()) {
	if (t.isNonstandard) continue;
	add('tera', Dex.toID(t.name), 'gen9customgame', `Garchomp\nAbility: Rough Skin\nTera Type: ${t.name}\n- Earthquake\n- Tera Blast`, 'move 2 terastallize', /^\|-terastallize\|/);
}
for (const [sp, mask, tera] of [['Ogerpon', null, 'Grass'], ['Ogerpon-Wellspring', 'Wellspring Mask', 'Water'],
	['Ogerpon-Hearthflame', 'Hearthflame Mask', 'Fire'], ['Ogerpon-Cornerstone', 'Cornerstone Mask', 'Rock']]) {
	add('tera', Dex.toID(sp), 'gen9customgame', `${sp}${mask ? ' @ ' + mask : ''}\nAbility: ${ability(Dex, sp)}\nTera Type: ${tera}\n- Ivy Cudgel\n- Protect`, 'move 1 terastallize', /^\|-terastallize\|/);
}
add('tera', 'terapagos', 'gen9customgame', 'Terapagos\nAbility: Tera Shift\nTera Type: Stellar\n- Tera Starstorm\n- Protect', 'move 1 terastallize', /^\|-terastallize\|/);

let ok = 0;
const fails = [];
for (const f of fs.readdirSync(OUT)) if (f.startsWith('mech_')) fs.unlinkSync(path.join(OUT, f));
cases.forEach((c, i) => {
	const seed = `${i + 1},${i * 3 + 2},${i * 5 + 3},${i * 7 + 4}`;
	let r;
	try { r = run(c.format, seed, c.team, c.choice, c.marker); } catch (e) { r = { error: String(e).slice(0, 200) }; }
	if (r.error) { fails.push(`${c.kind}/${c.id}: ${r.error}`); return; }
	fs.writeFileSync(path.join(OUT, `mech_${c.kind}_${c.id}.json`), JSON.stringify(r));
	ok++;
});
const byKind = {};
for (const c of cases) byKind[c.kind] = (byKind[c.kind] || 0) + 1;
console.log(`${ok}/${cases.length} combates de mecánicas`, byKind);
if (fails.length) console.log('Sin fixture:\n  ' + fails.join('\n  '));
