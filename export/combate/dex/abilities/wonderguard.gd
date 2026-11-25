extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (wonderguard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if ((((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status")))) or (JS.seq(JS.getp(move, "id"), "struggle"))):
		return null
	if ((JS.seq(JS.getp(move, "id"), "skydrop")) and (not (JS.truthy(JS.getp(source.volatiles, "skydrop"))))):
		return null
	battle.debug(("Wonder Guard immunity: " + JS.string(JS.getp(move, "id"))))
	if (((target.runEffectiveness(move) <= 0)) or (not (target.runImmunity(move)))):
		if JS.getp(move, "smartTarget"):
			JS.setp(move, "smartTarget", false)
		else:
			battle.add("-immune", target, "[from] ability: Wonder Guard")
		return JS.NULL

