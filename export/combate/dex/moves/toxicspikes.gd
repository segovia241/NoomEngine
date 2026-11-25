extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (toxicspikes).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_side_start(battle, side = null):
	battle.add("-sidestart", side, "move: Toxic Spikes")
	JS.setp(battle.effectState, "layers", 1)

func condition__on_side_restart(battle, side = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		return false
	battle.add("-sidestart", side, "move: Toxic Spikes")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

func condition__on_switch_in(battle, pokemon = null):
	if not (pokemon.isGrounded()):
		return null
	if pokemon.hasType("Poison"):
		battle.add("-sideend", pokemon.side, "move: Toxic Spikes", ("[of] " + JS.string(pokemon)))
		pokemon.side.removeSideCondition("toxicspikes")
	elif ((pokemon.hasType("Steel")) or (pokemon.hasItem("heavydutyboots"))):
		pass
	elif (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		pokemon.trySetStatus("tox", JS.getp(pokemon.side.foe.active, 0))
	else:
		pokemon.trySetStatus("psn", JS.getp(pokemon.side.foe.active, 0))

