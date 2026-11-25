extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (filletaway).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	if (((JS.to_num(source.hp) <= JS.div(source.maxhp, 2))) or (JS.seq(source.maxhp, 1))):
		return false

func on_try_hit(battle, pokemon = null, target = null, move = null):
	if not (JS.truthy(battle.boost(JS.getp(move, "boosts")))):
		return JS.NULL
	JS.del(move, "boosts")

func on_hit(battle, pokemon = null):
	battle.directDamage(JS.div(pokemon.maxhp, 2))

