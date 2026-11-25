extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (lightningrod).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Electric"))):
		if not (JS.truthy(battle.boost({"spa": 1}))):
			battle.add("-immune", target, "[from] ability: Lightning Rod")
		return JS.NULL

func on_any_redirect_target(battle, target = null, source = null, source2 = null, move = null):
	if (((not (JS.getp(move, "type") == "Electric"))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "pledgecombo")))):
		return null
	var redirectTarget = ("normal" if JS.includes(["randomNormal", "adjacentFoe"], JS.getp(move, "target")) else JS.getp(move, "target"))
	if battle.validTarget(JS.getp(battle.effectState, "target"), source, redirectTarget):
		if JS.getp(move, "smartTarget"):
			JS.setp(move, "smartTarget", false)
		if (not JS.seq(JS.getp(battle.effectState, "target"), target)):
			battle.add("-activate", JS.getp(battle.effectState, "target"), "ability: Lightning Rod")
		return JS.getp(battle.effectState, "target")

