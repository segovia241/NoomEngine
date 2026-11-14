extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (flashfire).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Fire"))):
		JS.setp(move, "accuracy", true)
		if not (JS.truthy(target.addVolatile("flashfire"))):
			battle.add("-immune", target, "[from] ability: Flash Fire")
		return JS.NULL

func on_end(battle, pokemon = null):
	JS.call_method(pokemon, "removeVolatile", ["flashfire"])

func condition__on_start(battle, target = null):
	battle.add("-start", target, "ability: Flash Fire")

func condition__on_modify_atk(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Fire")) and (attacker.hasAbility("flashfire"))):
		battle.debug("Flash Fire boost")
		return battle.chainModify(1.5)

func condition__on_modify_sp_a(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Fire")) and (attacker.hasAbility("flashfire"))):
		battle.debug("Flash Fire boost")
		return battle.chainModify(1.5)

func condition__on_end(battle, target = null):
	battle.add("-end", target, "ability: Flash Fire", "[silent]")

