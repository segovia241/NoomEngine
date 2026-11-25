extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (thermalexchange).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.boost({"atk": 1})

func on_update(battle, pokemon = null):
	if JS.seq(pokemon.status, "brn"):
		battle.add("-activate", pokemon, "ability: Thermal Exchange")
		pokemon.cureStatus()

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if (not JS.seq(JS.getp(status, "id"), "brn")):
		return null
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Thermal Exchange")
	return false

