extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (insomnia).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if JS.seq(pokemon.status, "slp"):
		battle.add("-activate", pokemon, "ability: Insomnia")
		pokemon.cureStatus()

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if (not JS.seq(JS.getp(status, "id"), "slp")):
		return null
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Insomnia")
	return false

func on_try_add_volatile(battle, status = null, target = null):
	if JS.seq(JS.getp(status, "id"), "yawn"):
		battle.add("-immune", target, "[from] ability: Insomnia")
		return JS.NULL

