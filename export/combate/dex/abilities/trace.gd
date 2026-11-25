extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (trace).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	JS.setp(battle.effectState, "seek", true)
	var _f1 = func(foeActive = null):
		return JS.seq(foeActive.ability, "noability")
	if JS.some(pokemon.adjacentFoes(), _f1):
		JS.setp(battle.effectState, "seek", false)
	if pokemon.hasItem("Ability Shield"):
		battle.add("-block", pokemon, "item: Ability Shield")
		JS.setp(battle.effectState, "seek", false)
	if JS.truthy(JS.getp(battle.effectState, "seek")):
		battle.singleEvent("Update", battle.effect, battle.effectState, pokemon)

func on_update(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "seek"))):
		return null
	var _f1 = func(target = null):
		return ((not (JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "notrace")))) and ((not JS.seq(target.ability, "noability"))))
	var possibleTargets = JS.filter(pokemon.adjacentFoes(), _f1)
	if not (JS.truthy(possibleTargets.size())):
		return null
	var target_2 = battle.sample(possibleTargets)
	var ability = target_2.getAbility()
	pokemon.setAbility(ability, target_2)

