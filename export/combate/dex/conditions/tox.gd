extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (tox).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null, source = null, sourceEffect = null):
	JS.setp(battle.effectState, "stage", 0)
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "toxicorb"):
		battle.add("-status", target, "tox", "[from] item: Toxic Orb")
	elif ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-status", target, "tox", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-status", target, "tox")

func on_switch_in(battle):
	JS.setp(battle.effectState, "stage", 0)

func on_residual(battle, pokemon = null):
	if (JS.to_num(JS.getp(battle.effectState, "stage")) < 15):
		JS.setp(battle.effectState, "stage", JS.to_num(JS.getp(battle.effectState, "stage")) + 1)
	battle.damage((JS.call_fn(battle.clampIntRange, battle, [JS.div(pokemon.baseMaxhp, 16), 1]) * JS.to_num(JS.getp(battle.effectState, "stage"))))

