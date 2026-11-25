extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (galewings).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_priority(battle, priority = null, pokemon = null, target = null, move = null):
	if ((((null if JS.nullish(move) else JS.getp(move, "type")) == "Flying")) and (JS.seq(pokemon.hp, pokemon.maxhp))):
		return (priority + 1)

