extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (perishsong).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit_field(battle, target = null, source = null, move = null):
	var result = false
	var message = false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.seq(battle.runEvent("Invulnerability", pokemon, source, move), false):
			battle.add("-miss", source, pokemon)
			result = true
		elif JS.is_null(battle.runEvent("TryHit", pokemon, source, move)):
			result = true
		elif not (JS.truthy(JS.getp(pokemon.volatiles, "perishsong"))):
			pokemon.addVolatile("perishsong")
			battle.add("-start", pokemon, "perish3", "[silent]")
			result = true
			message = true
	if not (result):
		return false
	if message:
		battle.add("-fieldactivate", "move: Perish Song")

func condition__on_end(battle, target = null):
	battle.add("-start", target, "perish0")
	target.faint()

func condition__on_residual(battle, pokemon = null):
	var duration = JS.getp(JS.getp(pokemon.volatiles, "perishsong"), "duration")
	battle.add("-start", pokemon, ("perish" + JS.string(duration)))

