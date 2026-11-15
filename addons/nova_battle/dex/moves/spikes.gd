extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (spikes).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_side_start(battle, side = null):
	battle.add("-sidestart", side, "Spikes")
	JS.setp(battle.effectState, "layers", 1)

func condition__on_side_restart(battle, side = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 3):
		return false
	battle.add("-sidestart", side, "Spikes")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

func condition__on_switch_in(battle, pokemon = null):
	if ((not (pokemon.isGrounded())) or (pokemon.hasItem("heavydutyboots"))):
		return null
	var damageAmounts = [0, 3, 4, 6]
	battle.damage(JS.div((JS.to_num(JS.getp(damageAmounts, JS.getp(battle.effectState, "layers"))) * pokemon.maxhp), 24))

