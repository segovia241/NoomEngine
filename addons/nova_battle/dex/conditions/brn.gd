extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (brn).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null, source = null, sourceEffect = null):
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "flameorb"):
		battle.add("-status", target, "brn", "[from] item: Flame Orb")
	elif ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-status", target, "brn", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-status", target, "brn")

func on_residual(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 16))

