extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (grudge).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-singlemove", pokemon, "Grudge")

func condition__on_faint(battle, target = null, source = null, effect = null):
	if ((not (JS.truthy((null if JS.nullish(source) else source.hp)))) or (not (JS.truthy(effect)))):
		return null
	if (((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(JS.getp(effect, "flags"), "futuremove")))))) and (JS.truthy(source.lastMove))):
		var move = source.lastMove
		if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
			move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
		var _it1 = source.moveSlots
		var _i2 = 0
		while _i2 < _it1.size():
			var moveSlot = _it1[_i2]
			_i2 += 1
			if JS.seq(JS.getp(moveSlot, "id"), JS.getp(move, "id")):
				JS.setp(moveSlot, "pp", 0)
				battle.add("-activate", source, "move: Grudge", JS.getp(move, "name"))

func condition__on_before_move(battle, pokemon = null):
	battle.debug("removing Grudge before attack")
	pokemon.removeVolatile("grudge")

