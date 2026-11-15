'use strict';
// Firma de una entrada del Dex: campos relevantes en orden fijo. La misma lógica está en
// tests/test_battle_dex_mods.gd (debe coincidir carácter a carácter).
const TABLES = ['species', 'moves', 'abilities', 'items', 'natures', 'types'];
const FIELDS = {
	species: ['name', 'exists', 'num', 'gen', 'types', 'baseStats', 'abilities', 'tier', 'doublesTier', 'natDexTier', 'isNonstandard', 'weightkg', 'requiredItem', 'battleOnly', 'changesFrom', 'prevo', 'evos', 'eggGroups'],
	moves: ['name', 'exists', 'num', 'gen', 'type', 'category', 'basePower', 'accuracy', 'pp', 'priority', 'target', 'isNonstandard', 'flags', 'secondaries', 'critRatio', 'drain', 'recoil', 'boosts', 'isZ', 'isMax'],
	abilities: ['name', 'exists', 'num', 'gen', 'rating', 'isNonstandard', 'flags'],
	items: ['name', 'exists', 'num', 'gen', 'isNonstandard', 'megaStone', 'zMove', 'onPlate', 'fling', 'naturalGift', 'isBerry', 'isGem'],
	natures: ['name', 'exists', 'plus', 'minus'],
	types: ['name', 'exists', 'damageTaken', 'HPivs', 'isNonstandard'],
};
function norm(v) {
	if (v === undefined) return null;
	if (Array.isArray(v)) return v.map(norm);
	if (v && typeof v === 'object') {
		const o = {};
		for (const k of Object.keys(v).sort()) if (typeof v[k] !== 'function' && v[k] !== undefined) o[k] = norm(v[k]);
		return o;
	}
	if (typeof v === 'function') return null;
	return v;
}
function lines(dex, table) {
	const all = table === 'types' ? dex.types.all() : dex[table].all();
	return all.map(e => e.id + '=' + JSON.stringify(FIELDS[table].map(f => norm(e[f])))).sort();
}
module.exports = { TABLES, FIELDS, lines };
