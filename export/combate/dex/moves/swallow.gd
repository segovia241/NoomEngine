extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (swallow).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null, move = null):
	if (JS.getp(move, "sourceEffect") == "snatch"):
		return null
	return (not not (JS.truthy(JS.getp(source.volatiles, "stockpile"))))

func on_hit(battle, pokemon = null):
	var layers = ((null if JS.nullish(JS.getp(pokemon.volatiles, "stockpile")) else JS.getp(JS.getp(pokemon.volatiles, "stockpile"), "layers")) if JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, "stockpile")) else JS.getp(JS.getp(pokemon.volatiles, "stockpile"), "layers"))) else 1)
	var healAmount = [0.25, 0.5, 1]
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, JS.getp(healAmount, (JS.to_num(layers) - 1)))))))
	if not (success):
		battle.add("-fail", pokemon, "heal")
	pokemon.removeVolatile("stockpile")
	return (success if (success) else battle.NOT_FAIL)

