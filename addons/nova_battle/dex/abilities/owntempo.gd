extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (owntempo).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "confusion")):
		battle.add("-activate", pokemon, "ability: Own Tempo")
		pokemon.removeVolatile("confusion")

func on_try_add_volatile(battle, status = null, pokemon = null):
	if JS.seq(JS.getp(status, "id"), "confusion"):
		return JS.NULL

func on_hit(battle, target = null, source = null, move = null):
	if JS.seq((null if JS.nullish(move) else JS.getp(move, "volatileStatus")), "confusion"):
		battle.add("-immune", target, "confusion", "[from] ability: Own Tempo")

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if (((JS.getp(effect, "name") == "Intimidate")) and (JS.truthy(JS.getp(boost, "atk")))):
		JS.del(boost, "atk")
		battle.add("-fail", target, "unboost", "atk", "[from] ability: Own Tempo", ("[of] " + JS.string(target)))

