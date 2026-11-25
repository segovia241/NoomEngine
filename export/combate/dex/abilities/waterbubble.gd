extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (waterbubble).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_atk(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		return battle.chainModify(0.5)

func on_source_modify_sp_a(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		return battle.chainModify(0.5)

func on_modify_atk(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		return battle.chainModify(2)

func on_modify_sp_a(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		return battle.chainModify(2)

func on_update(battle, pokemon = null):
	if JS.seq(pokemon.status, "brn"):
		battle.add("-activate", pokemon, "ability: Water Bubble")
		pokemon.cureStatus()

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if (not JS.seq(JS.getp(status, "id"), "brn")):
		return null
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Water Bubble")
	return false

