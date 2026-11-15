extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (endeavor).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func damage_callback(battle, pokemon = null, target = null):
	return (target.getUndynamaxedHP() - pokemon.hp)

func on_try_immunity(battle, target = null, pokemon = null):
	return (JS.to_num(pokemon.hp) < JS.to_num(target.hp))

