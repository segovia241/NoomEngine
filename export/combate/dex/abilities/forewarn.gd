extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (forewarn).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var warnMoves = []
	var warnBp = 1
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		var _it3 = target.moveSlots
		var _i4 = 0
		while _i4 < _it3.size():
			var moveSlot = _it3[_i4]
			_i4 += 1
			var move = battle.dex.moves.get_(JS.getp(moveSlot, "move"))
			var bp = JS.getp(move, "basePower")
			if JS.getp(move, "ohko"):
				bp = 150
			if ((((JS.seq(JS.getp(move, "id"), "counter")) or (JS.seq(JS.getp(move, "id"), "metalburst")))) or (JS.seq(JS.getp(move, "id"), "mirrorcoat"))):
				bp = 120
			if JS.seq(bp, 1):
				bp = 80
			if ((not (JS.truthy(bp))) and ((not (JS.getp(move, "category") == "Status")))):
				bp = 80
			if (bp > warnBp):
				warnMoves = [[move, target]]
				warnBp = bp
			elif JS.seq(bp, warnBp):
				warnMoves.append([move, target])
	if not (JS.truthy(warnMoves.size())):
		return null
	var _t5 = battle.sample(warnMoves)
	var warnMoveName = JS.getp(_t5, 0)
	var warnTarget = JS.getp(_t5, 1)
	battle.add("-activate", pokemon, "ability: Forewarn", warnMoveName, ("[of] " + JS.string(warnTarget)))

