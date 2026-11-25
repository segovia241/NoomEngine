extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (commander).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_any_switch_in(battle):
	JS.call_fn((JS.getp((battle.effect), "onUpdate")), battle, [JS.getp(battle.effectState, "target")])

func on_start(battle, pokemon = null):
	JS.call_fn((JS.getp((battle.effect), "onUpdate")), battle, [pokemon])

func on_update(battle, pokemon = null):
	if (not (battle.gameType == "doubles")):
		return null
	var _t1 = battle.queue.peek()
	if JS.seq((null if JS.nullish(_t1) else JS.getp(_t1, "choice")), "runSwitch"):
		return null
	var ally = JS.getp(pokemon.allies(), 0)
	if ((JS.truthy(pokemon.switchFlag)) or (JS.truthy((null if JS.nullish(ally) else ally.switchFlag)))):
		return null
	if ((((not (ally)) or ((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Tatsugiri"))))) or ((not (JS.getp(ally.baseSpecies, "baseSpecies") == "Dondozo")))):
		if JS.truthy(pokemon.getVolatile("commanding")):
			pokemon.removeVolatile("commanding")
		return null
	if not (JS.truthy(pokemon.getVolatile("commanding"))):
		if JS.truthy(ally.getVolatile("commanded")):
			return null
		battle.queue.cancelAction(pokemon)
		battle.add("-activate", pokemon, "ability: Commander", ("[of] " + JS.string(ally)))
		pokemon.addVolatile("commanding")
		ally.addVolatile("commanded", pokemon)
	else:
		if not (ally.fainted):
			return null
		pokemon.removeVolatile("commanding")

