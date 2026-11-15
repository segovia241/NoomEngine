extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (ivycudgel).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, target = null, source = null, move = null):
	if (not (JS.getp(move, "type") == "Grass")):
		battle.attrLastMove(("[anim] Ivy Cudgel " + JS.getp(move, "type")))

func on_modify_type(battle, move = null, pokemon = null):
	var _sw1 = JS.getp(pokemon.species, "name")
	if JS.seq(_sw1, "Ogerpon-Wellspring") or JS.seq(_sw1, "Ogerpon-Wellspring-Tera"):
		JS.setp(move, "type", "Water")
	elif JS.seq(_sw1, "Ogerpon-Hearthflame") or JS.seq(_sw1, "Ogerpon-Hearthflame-Tera"):
		JS.setp(move, "type", "Fire")
	elif JS.seq(_sw1, "Ogerpon-Cornerstone") or JS.seq(_sw1, "Ogerpon-Cornerstone-Tera"):
		JS.setp(move, "type", "Rock")

