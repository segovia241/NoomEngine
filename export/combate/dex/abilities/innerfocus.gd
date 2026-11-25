extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (innerfocus).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_add_volatile(battle, status = null, pokemon = null):
	if JS.seq(JS.getp(status, "id"), "flinch"):
		return JS.NULL

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if (((JS.getp(effect, "name") == "Intimidate")) and (JS.truthy(JS.getp(boost, "atk")))):
		JS.del(boost, "atk")
		battle.add("-fail", target, "unboost", "atk", "[from] ability: Inner Focus", ("[of] " + JS.string(target)))

