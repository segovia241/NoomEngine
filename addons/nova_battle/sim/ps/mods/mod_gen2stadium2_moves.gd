class_name PSModGen2stadium2Moves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2stadium2/moves.ts.

static var Moves: Dictionary = {
	"bellydrum": {"inherit": true, "onHit": JSFunction.new(PSModGen2stadium2Moves._bellydrum_onHit_1, true)},
	"destinybond": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen2stadium2Moves._destinybond_onPrepareHit_2, true)},
	"haze": {"inherit": true, "onHitField": JSFunction.new(PSModGen2stadium2Moves._haze_onHitField_3, true)},
	"perishsong": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen2stadium2Moves._perishsong_onPrepareHit_4, true)},
}

static func _bellydrum_onHit_1(battle, target = null):
	if (((JS.to_num(JS.getp(target.boosts, "atk")) >= 6)) or ((JS.to_num(target.hp) <= JS.div(target.maxhp, 2)))):
		return false
	battle.directDamage(JS.div(target.maxhp, 2))
	var originalStage = JS.getp(target.boosts, "atk")
	var currentStage = originalStage
	var boosts = 0
	var loopStage = 0
	while (currentStage < 6):
		loopStage = currentStage
		currentStage = currentStage + 1
		if (currentStage < 6):
			currentStage = currentStage + 1
		JS.setp(target.boosts, "atk", loopStage)
		if (target.getStat("atk", false, true) < 999):
			JS.setp(target.boosts, "atk", currentStage)
			continue
		JS.setp(target.boosts, "atk", (currentStage - 1))
		break
	boosts = (JS.getp(target.boosts, "atk") - originalStage)
	JS.setp(target.boosts, "atk", originalStage)
	battle.boost({"atk": boosts})

static func _destinybond_onPrepareHit_2(battle, pokemon = null):
	if JS.seq(pokemon.side.pokemonLeft, 1):
		battle.hint("In Pokemon Stadium 2, Destiny Bond fails if it is being used by your last Pokemon.")
		return false

static func _haze_onHitField_3(battle):
	battle.add("-clearallboost")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearBoosts()
		pokemon.removeVolatile("brnattackdrop")
		pokemon.removeVolatile("parspeeddrop")

static func _perishsong_onPrepareHit_4(battle, pokemon = null):
	if JS.seq(pokemon.side.pokemonLeft, 1):
		battle.hint("In Pokemon Stadium 2, Perish Song fails if it is being used by your last Pokemon.")
		return false

