extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (stancechange).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, attacker = null, defender = null):
	if (((not (JS.getp(attacker.species, "baseSpecies") == "Aegislash"))) or (attacker.transformed)):
		return null
	if (((JS.getp(move, "category") == "Status")) and ((not JS.seq(JS.getp(move, "id"), "kingsshield")))):
		return null
	var targetForme = (("Aegislash" if JS.seq(JS.getp(move, "id"), "kingsshield") else "Aegislash-Blade"))
	if (not JS.seq(JS.getp(attacker.species, "name"), targetForme)):
		attacker.formeChange(targetForme)

