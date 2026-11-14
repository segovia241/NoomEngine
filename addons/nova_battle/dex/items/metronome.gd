extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (metronome).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	pokemon.addVolatile("metronome")

func condition__on_start(battle, pokemon = null):
	JS.setp(battle.effectState, "lastMove", "")
	JS.setp(battle.effectState, "numConsecutive", 0)

func condition__on_try_move(battle, pokemon = null, target = null, move = null):
	if not (pokemon.hasItem("metronome")):
		pokemon.removeVolatile("metronome")
		return null
	if JS.getp(move, "callsMove"):
		return null
	if ((JS.seq(JS.getp(battle.effectState, "lastMove"), JS.getp(move, "id"))) and (pokemon.moveLastTurnResult)):
		JS.setp(battle.effectState, "numConsecutive", JS.to_num(JS.getp(battle.effectState, "numConsecutive")) + 1)
	elif JS.truthy(JS.getp(pokemon.volatiles, "twoturnmove")):
		if (not JS.seq(JS.getp(battle.effectState, "lastMove"), JS.getp(move, "id"))):
			JS.setp(battle.effectState, "numConsecutive", 1)
		else:
			JS.setp(battle.effectState, "numConsecutive", JS.to_num(JS.getp(battle.effectState, "numConsecutive")) + 1)
	else:
		JS.setp(battle.effectState, "numConsecutive", 0)
	JS.setp(battle.effectState, "lastMove", JS.getp(move, "id"))

func condition__on_modify_damage(battle, damage = null, source = null, target = null, move = null):
	var dmgMod = [4096, 4915, 5734, 6553, 7372, 8192]
	var numConsecutive = (5 if (JS.to_num(JS.getp(battle.effectState, "numConsecutive")) > 5) else JS.getp(battle.effectState, "numConsecutive"))
	battle.debug(("Current Metronome boost: " + JS.string(JS.getp(dmgMod, numConsecutive)) + "/4096"))
	return battle.chainModify([JS.getp(dmgMod, numConsecutive), 4096])

