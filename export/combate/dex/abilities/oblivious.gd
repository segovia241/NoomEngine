extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (oblivious).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "attract")):
		battle.add("-activate", pokemon, "ability: Oblivious")
		pokemon.removeVolatile("attract")
		battle.add("-end", pokemon, "move: Attract", "[from] ability: Oblivious")
	if JS.truthy(JS.getp(pokemon.volatiles, "taunt")):
		battle.add("-activate", pokemon, "ability: Oblivious")
		pokemon.removeVolatile("taunt")

func on_immunity(battle, type = null, pokemon = null):
	if (type == "attract"):
		return false

func on_try_hit(battle, pokemon = null, target = null, move = null):
	if ((((JS.seq(JS.getp(move, "id"), "attract")) or (JS.seq(JS.getp(move, "id"), "captivate")))) or (JS.seq(JS.getp(move, "id"), "taunt"))):
		battle.add("-immune", pokemon, "[from] ability: Oblivious")
		return JS.NULL

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if (((JS.getp(effect, "name") == "Intimidate")) and (JS.truthy(JS.getp(boost, "atk")))):
		JS.del(boost, "atk")
		battle.add("-fail", target, "unboost", "atk", "[from] ability: Oblivious", ("[of] " + JS.string(target)))

