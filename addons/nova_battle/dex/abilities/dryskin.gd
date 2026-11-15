extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (dryskin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Water"))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Dry Skin")
		return JS.NULL

func on_source_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		return battle.chainModify(1.25)

func on_weather(battle, target = null, source = null, effect = null):
	if (not JS.seq(target.effectiveWeather(), JS.getp(effect, "id"))):
		return null
	if ((JS.seq(JS.getp(effect, "id"), "raindance")) or (JS.seq(JS.getp(effect, "id"), "primordialsea"))):
		battle.heal(JS.div(target.baseMaxhp, 8))
	elif ((JS.seq(JS.getp(effect, "id"), "sunnyday")) or (JS.seq(JS.getp(effect, "id"), "desolateland"))):
		battle.damage(JS.div(target.baseMaxhp, 8), target, target)

