class_name PSModGen9ssbScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9ssb/scripts.ts.

static var usergroups = null
static var usergroupData = null
static var roomauth = null
static var PSEUDO_WEATHERS: Array = [
	"fairylock",
	"gravity",
	"iondeluge",
	"magicroom",
	"mudsport",
	"trickroom",
	"watersport",
	"wonderroom",
	"anfieldatmosphere",
]

static var Scripts: Dictionary = {
	"gen": 9,
	"inherit": "gen9",
	"boost": JSFunction.new(PSModGen9ssbScripts._Scripts_boost_1, true),
	"getActionSpeed": JSFunction.new(PSModGen9ssbScripts._Scripts_getActionSpeed_2, true),
	"resolveFaints": JSFunction.new(PSModGen9ssbScripts._Scripts_resolveFaints_3, true),
	"checkMoveMakesContact": JSFunction.new(PSModGen9ssbScripts._Scripts_checkMoveMakesContact_4, true),
	"runAction": JSFunction.new(PSModGen9ssbScripts._Scripts_runAction_5, true),
	"actions": {"terastallize": JSFunction.new(PSModGen9ssbScripts._actions_terastallize_6, true), "modifyDamage": JSFunction.new(PSModGen9ssbScripts._actions_modifyDamage_7, true), "switchIn": JSFunction.new(PSModGen9ssbScripts._actions_switchIn_8, true), "canTerastallize": JSFunction.new(PSModGen9ssbScripts._actions_canTerastallize_9, true), "runMegaEvo": JSFunction.new(PSModGen9ssbScripts._actions_runMegaEvo_10, true), "canMegaEvo": JSFunction.new(PSModGen9ssbScripts._actions_canMegaEvo_11, true), "canZMove": JSFunction.new(PSModGen9ssbScripts._actions_canZMove_12, true), "getZMove": JSFunction.new(PSModGen9ssbScripts._actions_getZMove_13, true), "hitStepAccuracy": JSFunction.new(PSModGen9ssbScripts._actions_hitStepAccuracy_14, true), "runMove": JSFunction.new(PSModGen9ssbScripts._actions_runMove_15, true), "hitStepMoveHitLoop": JSFunction.new(PSModGen9ssbScripts._actions_hitStepMoveHitLoop_16, true), "hitStepTryImmunity": JSFunction.new(PSModGen9ssbScripts._actions_hitStepTryImmunity_17, true), "spreadMoveHit": JSFunction.new(PSModGen9ssbScripts._actions_spreadMoveHit_18, true)},
	"pokemon": {"isGrounded": JSFunction.new(PSModGen9ssbScripts._pokemon_isGrounded_19, true), "effectiveWeather": JSFunction.new(PSModGen9ssbScripts._pokemon_effectiveWeather_20, true), "getMoveTargets": JSFunction.new(PSModGen9ssbScripts._pokemon_getMoveTargets_21, true)},
	"side": {"getChoice": JSFunction.new(PSModGen9ssbScripts._side_getChoice_22, true), "chooseSwitch": JSFunction.new(PSModGen9ssbScripts._side_chooseSwitch_23, true)},
	"queue": {"resolveAction": JSFunction.new(PSModGen9ssbScripts._queue_resolveAction_24, true)},
}

static func _static_init() -> void:
	usergroups = {}
	usergroupData = JS.split(JS.call_method(JS.invoke(PSUtils.FS, ["config/usergroups.csv"]), "readIfExistsSync", []), "\n")
	roomauth = {}

static func getRoomauth(name_ = null, room = null):
	var userid = PSDexDataMod.toID(name_)
	var roomid = PSDexDataMod.toID(room)
	if JS.truthy(JS.getp(PSModGen9ssbScripts.roomauth, roomid)):
		return (JS.getp(JS.getp(PSModGen9ssbScripts.roomauth, roomid), userid) if (JS.getp(JS.getp(PSModGen9ssbScripts.roomauth, roomid), userid)) else JS.NULL)
	var _t1 = JS.call_method(JS.invoke(PSUtils.FS, ["config/chatrooms.json"]), "readIfExistsSync", [])
	var roomsList = JS.json_parse((_t1 if (_t1) else "[]"))
	var _f2 = func(r = null):
		return JS.seq(PSDexDataMod.toID(JS.getp(r, "title")), roomid)
	var roomData = JS.find(roomsList, _f2)
	if not (JS.truthy(roomData)):
		return JS.NULL
	JS.setp(PSModGen9ssbScripts.roomauth, roomid, JS.getp(roomData, "auth"))
	return (JS.getp(JS.getp(PSModGen9ssbScripts.roomauth, roomid), userid) if (JS.getp(JS.getp(PSModGen9ssbScripts.roomauth, roomid), userid)) else JS.NULL)

static func getName(name_ = null):
	var userid = PSDexDataMod.toID(name_)
	if not (JS.truthy(userid)):
		JS.throw_error(JS.error("No/Invalid name passed to getSymbol", "Error"))
		return null
	var group = (JS.getp(PSModGen9ssbScripts.usergroups, userid) if (JS.getp(PSModGen9ssbScripts.usergroups, userid)) else " ")
	if (name_ == "Artemis"):
		group = "@"
	if (((name_ == "Jeopard-E")) or ((name_ == "Ice Kyubs"))):
		group = "*"
	return (JS.string(JS.floor_(JS.div(Time.get_unix_time_from_system() * 1000.0, 1000))) + "|" + group + name_)

static func enemyStaff(pokemon = null):
	var foePokemon = JS.getp(pokemon.side.foe.active, 0)
	if foePokemon.illusion:
		return foePokemon.illusion.name
	return foePokemon.name

static func changeSet(context = null, pokemon = null, newSet = null, changeAbility = null):
	if changeAbility == null:
		changeAbility = false
	if pokemon.transformed:
		return null
	var evs = {"hp": ((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "hp")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "hp"))) else 0), "atk": ((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "atk")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "atk"))) else 0), "def": ((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "def")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "def"))) else 0), "spa": ((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "spa")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "spa"))) else 0), "spd": ((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "spd")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "spd"))) else 0), "spe": ((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "spe")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "evs")) else JS.getp(JS.getp(newSet, "evs"), "spe"))) else 0)}
	var ivs = {"hp": ((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "hp")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "hp"))) else 31), "atk": ((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "atk")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "atk"))) else 31), "def": ((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "def")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "def"))) else 31), "spa": ((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "spa")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "spa"))) else 31), "spd": ((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "spd")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "spd"))) else 31), "spe": ((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "spe")) if JS.truthy((null if JS.nullish(JS.getp(newSet, "ivs")) else JS.getp(JS.getp(newSet, "ivs"), "spe"))) else 31)}
	JS.setp(pokemon.set_, "evs", evs)
	JS.setp(pokemon.set_, "ivs", ivs)
	if JS.truthy(JS.getp(newSet, "nature")):
		JS.setp(pokemon.set_, "nature", (context.sample(JS.getp(newSet, "nature")) if (JS.getp(newSet, "nature") is Array) else JS.getp(newSet, "nature")))
	var oldGender = JS.getp(pokemon.set_, "gender")
	if (((not JS.seq(JS.getp(pokemon.set_, "gender"), JS.getp(newSet, "gender")))) and (not ((JS.getp(newSet, "gender") is Array)))):
		JS.setp(pokemon.set_, "gender", JS.getp(newSet, "gender"))
		pokemon.gender = JS.getp(newSet, "gender")
	var oldShiny = JS.getp(pokemon.set_, "shiny")
	JS.setp(pokemon.set_, "shiny", (context.randomChance(1, JS.getp(newSet, "shiny")) if (JS.type_of(JS.getp(newSet, "shiny")) == "number") else (not not (JS.getp(newSet, "shiny")))))
	var percent = (JS.div(pokemon.hp, pokemon.baseMaxhp))
	if (JS.getp(newSet, "species") == "Shedinja"):
		percent = 1
	pokemon.formeChange(JS.getp(newSet, "species"), context.effect, true)
	if ((not (pokemon.terastallized)) and (JS.truthy(JS.getp(newSet, "teraType")))):
		var allTypes = context.dex.types.names()
		pokemon.teraType = (context.sample(allTypes) if JS.seq(JS.getp(newSet, "teraType"), "Any") else (context.sample(JS.getp(newSet, "teraType")) if (JS.getp(newSet, "teraType") is Array) else JS.getp(newSet, "teraType")))
	var details = pokemon.getUpdatedDetails()
	if (((not JS.seq(oldShiny, JS.getp(pokemon.set_, "shiny")))) or ((not JS.seq(oldGender, pokemon.gender)))):
		context.add("replace", pokemon, details)
	if changeAbility:
		pokemon.setAbility(JS.getp(newSet, "ability"), null, null, true)
	pokemon.baseMaxhp = (1 if (JS.getp(pokemon.species, "name") == "Shedinja") else JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(pokemon.species, "baseStats"), "hp")) + JS.getp(JS.getp(pokemon.set_, "ivs"), "hp")) + JS.floor_(JS.div(JS.getp(JS.getp(pokemon.set_, "evs"), "hp"), 4))) + 100)) * pokemon.level), 100) + 10)))
	var newMaxHP = pokemon.baseMaxhp
	pokemon.hp = JS.round_((newMaxHP * percent))
	pokemon.maxhp = newMaxHP
	context.add("-heal", pokemon, pokemon.getHealth, "[silent]")
	if JS.truthy(pokemon.item):
		var item = JS.getp(newSet, "item")
		if (not (JS.type_of(item) == "string")):
			item = JS.getp(item, context.random(item.size()))
		if (not JS.seq(JS.call_fn(context.toID, context, [item]), ((pokemon.item if JS.truthy(pokemon.item) else pokemon.lastItem)))):
			pokemon.setItem(item)
	if not (JS.truthy(JS.getp(pokemon.m, "datacorrupt"))):
		var newMoves = PSModGen9ssbScripts.changeMoves(context, pokemon, JS.concat(JS.getp(newSet, "moves"), [JS.getp(newSet, "signatureMove")]))
		pokemon.moveSlots = newMoves
		JS.setp((pokemon), "baseMoveSlots", newMoves)
	pokemon.canMegaEvo = context.actions.canMegaEvo(pokemon)
	pokemon.canUltraBurst = context.actions.canUltraBurst(pokemon)
	pokemon.canTerastallize = (JS.NULL if JS.is_null(pokemon.canTerastallize) else context.actions.canTerastallize(pokemon))
	context.add("message", (pokemon.name + " changed form!"))

static func changeMoves(context = null, pokemon = null, newMoves = null):
	var _f1 = func(m = null):
		return JS.div(JS.getp(m, "pp"), JS.getp(m, "maxpp"))
	var carryOver = JS.map(JS.arr_slice(pokemon.moveSlots), _f1)
	while (carryOver.size() < 4):
		carryOver.append(1)
	var result = []
	var slot = 0
	var _it2 = newMoves
	var _i3 = 0
	while _i3 < _it2.size():
		var newMove = _it2[_i3]
		_i3 += 1
		var moveName = (JS.getp(newMove, context.random(newMove.size())) if (newMove is Array) else newMove)
		var move = context.dex.moves.get_(JS.call_fn(context.toID, context, [moveName]))
		if not (JS.truthy(JS.getp(move, "id"))):
			continue
		var pp = context.calculatePP(move)
		var moveSlot = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": (pp * JS.to_num(JS.getp(carryOver, slot))), "maxpp": pp, "target": JS.getp(move, "target"), "disabled": false, "disabledSource": "", "used": false}
		result.append(moveSlot)
		slot = slot + 1
	return result

static func _Scripts_boost_1(this_, boost = null, target = null, source = null, effect = null, isSecondary = null, isSelf = null):
	if JS.truthy(this_.event):
		if not (target):
			target = JS.getp(this_.event, "target")
		if not (source):
			source = JS.getp(this_.event, "source")
		if not (JS.truthy(effect)):
			effect = this_.effect
	if not (JS.truthy((null if JS.nullish(target) else target.hp))):
		return 0
	if not (target.isActive):
		return false
	if (((JS.to_num(this_.gen) > 5)) and (not (JS.truthy(target.side.foePokemonLeft())))):
		return false
	boost = this_.runEvent("ChangeBoost", target, source, effect, JS.merge([boost]))
	boost = target.getCappedBoost(boost)
	boost = this_.runEvent("TryBoost", target, source, effect, JS.merge([boost]))
	var success = JS.NULL
	var boosted = isSecondary
	var boostName = null
	if (JS.getp(target.set_, "name") == "phoopes"):
		if JS.truthy(JS.getp(boost, "spa")):
			JS.setp(boost, "spd", JS.getp(boost, "spa"))
		if JS.truthy(JS.getp(boost, "spd")):
			JS.setp(boost, "spa", JS.getp(boost, "spd"))
	for _k1 in JS.keys(boost):
		boostName = _k1
		var currentBoost = {JS.key(boostName): JS.getp(boost, boostName)}
		var boostBy = target.boostBy(currentBoost)
		var msg = "-boost"
		if (((JS.to_num(JS.getp(boost, boostName)) < 0)) or (JS.seq(JS.getp(target.boosts, boostName), -6))):
			msg = "-unboost"
			boostBy = (-boostBy)
		if JS.truthy(boostBy):
			success = true
			var _sw2 = (null if JS.nullish(effect) else JS.getp(effect, "id"))
			var _ft3 = false
			var _cont4 = false
			while true:
				if _ft3 or JS.seq(_sw2, "bellydrum") or JS.seq(_sw2, "angerpoint"):
					_ft3 = true
					this_.add("-setboost", target, "atk", JS.getp(target.boosts, "atk"), ("[from] " + JS.getp(effect, "fullname")))
					break
				if _ft3 or JS.seq(_sw2, "bellydrum2"):
					_ft3 = true
					this_.add(msg, target, boostName, boostBy, "[silent]")
					this_.hint("In Gen 2, Belly Drum boosts by 2 when it fails.")
					break
				if _ft3 or JS.seq(_sw2, "zpower"):
					_ft3 = true
					this_.add(msg, target, boostName, boostBy, "[zeffect]")
					break
				if _ft3 or true:
					_ft3 = true
					if not (JS.truthy(effect)):
						break
					if (JS.getp(effect, "effectType") == "Move"):
						this_.add(msg, target, boostName, boostBy)
					elif (JS.getp(effect, "effectType") == "Item"):
						this_.add(msg, target, boostName, boostBy, ("[from] item: " + JS.getp(effect, "name")))
					else:
						if (((JS.getp(effect, "effectType") == "Ability")) and (not (boosted))):
							this_.add("-ability", target, JS.getp(effect, "name"), "boost")
							boosted = true
						this_.add(msg, target, boostName, boostBy)
					break
				break
			if _cont4:
				continue
			this_.runEvent("AfterEachBoost", target, source, effect, currentBoost)
		elif JS.seq((null if JS.nullish(effect) else JS.getp(effect, "effectType")), "Ability"):
			if ((isSecondary) or (isSelf)):
				this_.add(msg, target, boostName, boostBy)
		elif ((not (isSecondary)) and (not (isSelf))):
			this_.add(msg, target, boostName, boostBy)
	this_.runEvent("AfterBoost", target, source, effect, boost)
	if success:
		var _f5 = func(x = null):
			return (x > 0)
		if JS.some(JS.values(boost), _f5):
			target.statsRaisedThisTurn = true
		var _f6 = func(x_2 = null):
			return (x_2 < 0)
		if JS.some(JS.values(boost), _f6):
			target.statsLoweredThisTurn = true
	return success

static func _Scripts_getActionSpeed_2(this_, action = null):
	if JS.seq(JS.getp(action, "choice"), "move"):
		var move = JS.getp(action, "move")
		if JS.truthy(JS.getp(action, "zmove")):
			var zMoveName = this_.actions.getZMove(JS.getp(action, "move"), JS.getp(action, "pokemon"), true)
			if zMoveName:
				var zMove = this_.dex.getActiveMove(zMoveName)
				if ((JS.getp(zMove, "exists")) and (JS.getp(zMove, "isZ"))):
					move = zMove
		if JS.truthy(JS.getp(action, "maxMove")):
			var maxMoveName = this_.actions.getMaxMove(JS.getp(action, "maxMove"), JS.getp(action, "pokemon"))
			if JS.truthy(maxMoveName):
				var maxMove = this_.actions.getActiveMaxMove(JS.getp(action, "move"), JS.getp(action, "pokemon"))
				if ((JS.getp(maxMove, "exists")) and (JS.getp(maxMove, "isMax"))):
					move = maxMove
		var target = this_.getTarget(JS.getp(action, "pokemon"), JS.getp(action, "move"), JS.getp(action, "targetLoc"))
		var priority = JS.getp(this_.dex.moves.get_(JS.getp(move, "id")), "priority")
		priority = this_.singleEvent("ModifyPriority", move, JS.NULL, JS.getp(action, "pokemon"), target, JS.NULL, priority)
		priority = this_.runEvent("ModifyPriority", JS.getp(action, "pokemon"), target, move, priority)
		JS.setp(action, "priority", JS.add(priority, JS.getp(action, "fractionalPriority")))
		if (JS.to_num(this_.gen) > 5):
			JS.setp(JS.getp(action, "move"), "priority", priority)
	if not (JS.truthy(JS.getp(action, "pokemon"))):
		JS.setp(action, "speed", 1)
	else:
		JS.setp(action, "speed", JS.call_method(JS.getp(action, "pokemon"), "getActionSpeed", []))

static func _Scripts_resolveFaints_3(this_, _p1 = null):
	if _p1 == null:
		_p1 = {}
	var lastFaintFirst = JS.getp(_p1, "lastFaintFirst")
	if lastFaintFirst == null: lastFaintFirst = false
	var checkWinIfNoFaints = JS.getp(_p1, "checkWinIfNoFaints")
	if checkWinIfNoFaints == null: checkWinIfNoFaints = false
	var checkWin = JS.getp(_p1, "checkWin")
	if checkWin == null: checkWin = true
	if this_.ended:
		return null
	var length = this_.faintQueue.size()
	if not (JS.truthy(length)):
		if ((checkWinIfNoFaints) and (this_.checkWin())):
			return true
		return false
	if lastFaintFirst:
		JS.unshift(this_.faintQueue, [JS.getp(this_.faintQueue, (this_.faintQueue.size() - 1))])
		this_.faintQueue.pop_back()
	var faintQueueLeft = null
	var faintData = null
	while JS.truthy(this_.faintQueue.size()):
		faintQueueLeft = this_.faintQueue.size()
		faintData = this_.faintQueue.pop_front()
		var pokemon = JS.getp(faintData, "target")
		if ((not (pokemon.fainted)) and (JS.truthy(this_.runEvent("BeforeFaint", pokemon, JS.getp(faintData, "source"), JS.getp(faintData, "effect"))))):
			if not (pokemon.isActive):
				this_.add("message", (pokemon.name + " was killed by " + pokemon.side.name + "!"))
			else:
				this_.add("faint", pokemon)
			if JS.truthy(pokemon.side.pokemonLeft):
				pokemon.side.pokemonLeft = JS.to_num(pokemon.side.pokemonLeft) - 1
			if (JS.to_num(pokemon.side.totalFainted) < 100):
				pokemon.side.totalFainted = JS.to_num(pokemon.side.totalFainted) + 1
			this_.runEvent("Faint", pokemon, JS.getp(faintData, "source"), JS.getp(faintData, "effect"))
			this_.singleEvent("End", pokemon.getAbility(), pokemon.abilityState, pokemon)
			pokemon.clearVolatile(false)
			pokemon.fainted = true
			pokemon.illusion = JS.NULL
			pokemon.isActive = false
			pokemon.isStarted = false
			JS.del(pokemon, "terastallized")
			pokemon.side.faintedThisTurn = pokemon
			if (this_.faintQueue.size() >= faintQueueLeft):
				checkWin = true
	if (JS.to_num(this_.gen) <= 1):
		this_.queue.clear()
	elif (((JS.to_num(this_.gen) <= 3)) and ((this_.gameType == "singles"))):
		var _it2 = this_.getAllActive()
		var _i3 = 0
		while _i3 < _it2.size():
			var pokemon_2 = _it2[_i3]
			_i3 += 1
			if (JS.to_num(this_.gen) <= 2):
				this_.queue.cancelMove(pokemon_2)
			else:
				this_.queue.cancelAction(pokemon_2)
	if ((checkWin) and (this_.checkWin(faintData))):
		return true
	if ((JS.truthy(faintData)) and (JS.truthy(length))):
		this_.runEvent("AfterFaint", JS.getp(faintData, "target"), JS.getp(faintData, "source"), JS.getp(faintData, "effect"), length)
	return false

static func _Scripts_checkMoveMakesContact_4(this_, move = null, attacker = null, defender = null, announcePads = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "contact"))) and (attacker.hasItem("protectivepads"))):
		if announcePads:
			this_.add("-activate", defender, JS.getp(this_.effect, "fullname"))
			this_.add("-activate", attacker, "item: Protective Pads")
		return false
	if JS.seq(JS.getp(move, "id"), "wonderwing"):
		return false
	return (not not (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact"))))

static func _Scripts_runAction_5(this_, action = null):
	var pokemonOriginalHP = (null if JS.nullish(JS.getp(action, "pokemon")) else JS.getp(action, "pokemon").hp)
	var residualPokemon = []
	var _sw1 = JS.getp(action, "choice")
	var _ft2 = false
	var _cont3 = false
	while true:
		if _ft2 or JS.seq(_sw1, "start"):
			_ft2 = true
			if true:
				var _it4 = this_.sides
				var _i5 = 0
				while _i5 < _it4.size():
					var side = _it4[_i5]
					_i5 += 1
					if JS.truthy(side.pokemonLeft):
						side.pokemonLeft = side.pokemon.size()
					this_.add("teamsize", side.id, side.pokemon.size())
				this_.add("start")
				var _it6 = this_.getAllPokemon()
				var _i7 = 0
				while _i7 < _it6.size():
					var pokemon = _it6[_i7]
					_i7 += 1
					this_.singleEvent("BattleStart", this_.dex.conditions.getByID(JS.getp(pokemon.species, "id")), pokemon.speciesState, pokemon)
				(null if JS.nullish(JS.getp(this_.format, "onBattleStart")) else JS.call_fn(JS.getp(this_.format, "onBattleStart"), this_, []))
				var _it8 = JS.iter(JS.call_method(this_.ruleTable, "keys", []))
				var _i9 = 0
				while _i9 < _it8.size():
					var rule = _it8[_i9]
					_i9 += 1
					if "+*-!".contains(JS.char_at(rule, 0)):
						continue
					var subFormat = this_.dex.formats.get_(rule)
					(null if JS.nullish(JS.getp(subFormat, "onBattleStart")) else JS.call_fn(JS.getp(subFormat, "onBattleStart"), this_, []))
				var _it10 = this_.sides
				var _i11 = 0
				while _i11 < _it10.size():
					var side_2 = _it10[_i11]
					_i11 += 1
					var i = 0
					while (i < side_2.active.size()):
						if not (JS.truthy(side_2.pokemonLeft)):
							JS.setp(side_2.active, i, JS.getp(side_2.pokemon, i))
							JS.getp(side_2.active, i).fainted = true
							JS.getp(side_2.active, i).hp = 0
						else:
							this_.actions.switchIn(JS.getp(side_2.pokemon, i), i)
						i = i + 1
				this_.midTurn = true
				break
		if _ft2 or JS.seq(_sw1, "move"):
			_ft2 = true
			if not (JS.getp(action, "pokemon").isActive):
				return false
			if JS.getp(action, "pokemon").fainted:
				return false
			this_.actions.runMove(JS.getp(action, "move"), JS.getp(action, "pokemon"), JS.getp(action, "targetLoc"), {"sourceEffect": JS.getp(action, "sourceEffect"), "zMove": JS.getp(action, "zmove"), "maxMove": JS.getp(action, "maxMove"), "originalTarget": JS.getp(action, "originalTarget")})
			break
		if _ft2 or JS.seq(_sw1, "megaEvo"):
			_ft2 = true
			this_.actions.runMegaEvo(JS.getp(action, "pokemon"))
			break
		if _ft2 or JS.seq(_sw1, "runDynamax"):
			_ft2 = true
			JS.getp(action, "pokemon").addVolatile("dynamax")
			JS.getp(action, "pokemon").side.dynamaxUsed = true
			if JS.getp(action, "pokemon").side.allySide:
				JS.getp(action, "pokemon").side.allySide.dynamaxUsed = true
			break
		if _ft2 or JS.seq(_sw1, "terastallize"):
			_ft2 = true
			this_.actions.terastallize(JS.getp(action, "pokemon"))
			break
		if _ft2 or JS.seq(_sw1, "beforeTurnMove"):
			_ft2 = true
			if not (JS.getp(action, "pokemon").isActive):
				return false
			if JS.getp(action, "pokemon").fainted:
				return false
			this_.debug(("before turn callback: " + JS.string(JS.getp(JS.getp(action, "move"), "id"))))
			var target = this_.getTarget(JS.getp(action, "pokemon"), JS.getp(action, "move"), JS.getp(action, "targetLoc"))
			if not (target):
				return false
			if not (JS.truthy(JS.getp(JS.getp(action, "move"), "beforeTurnCallback"))):
				JS.throw_error(JS.error("beforeTurnMove has no beforeTurnCallback", "Error"))
				return null
			JS.call_fn(JS.getp(JS.getp(action, "move"), "beforeTurnCallback"), this_, [JS.getp(action, "pokemon"), target])
			break
		if _ft2 or JS.seq(_sw1, "priorityChargeMove"):
			_ft2 = true
			if not (JS.getp(action, "pokemon").isActive):
				return false
			if JS.getp(action, "pokemon").fainted:
				return false
			this_.debug(("priority charge callback: " + JS.string(JS.getp(JS.getp(action, "move"), "id"))))
			if not (JS.truthy(JS.getp(JS.getp(action, "move"), "priorityChargeCallback"))):
				JS.throw_error(JS.error("priorityChargeMove has no priorityChargeCallback", "Error"))
				return null
			JS.call_fn(JS.getp(JS.getp(action, "move"), "priorityChargeCallback"), this_, [JS.getp(action, "pokemon")])
			break
		if _ft2 or JS.seq(_sw1, "event"):
			_ft2 = true
			this_.runEvent(JS.getp(action, "event"), JS.getp(action, "pokemon"))
			break
		if _ft2 or JS.seq(_sw1, "team"):
			_ft2 = true
			if JS.seq(JS.getp(action, "index"), 0):
				JS.getp(action, "pokemon").side.pokemon = []
			JS.getp(action, "pokemon").side.pokemon.append(JS.getp(action, "pokemon"))
			JS.getp(action, "pokemon").position = JS.getp(action, "index")
			return null
		if _ft2 or JS.seq(_sw1, "pass"):
			_ft2 = true
			return null
		if _ft2 or JS.seq(_sw1, "instaswitch") or JS.seq(_sw1, "switch"):
			_ft2 = true
			if (((JS.getp(action, "choice") == "switch")) and (JS.truthy(JS.getp(action, "pokemon").status))):
				this_.singleEvent("CheckShow", this_.dex.abilities.getByID("naturalcure"), JS.NULL, JS.getp(action, "pokemon"))
			this_.actions.switchIn(JS.getp(action, "target"), JS.getp(action, "pokemon").position, JS.getp(action, "sourceEffect"))
			break
		if _ft2 or JS.seq(_sw1, "revivalblessing"):
			_ft2 = true
			JS.getp(action, "pokemon").side.pokemonLeft = JS.to_num(JS.getp(action, "pokemon").side.pokemonLeft) + 1
			if (JS.to_num(JS.getp(action, "target").position) < JS.getp(action, "pokemon").side.active.size()):
				this_.queue.addChoice({"choice": "instaswitch", "pokemon": JS.getp(action, "target"), "target": JS.getp(action, "target")})
			JS.getp(action, "target").fainted = false
			JS.getp(action, "target").faintQueued = false
			JS.getp(action, "target").subFainted = false
			JS.getp(action, "target").status = ""
			JS.getp(action, "target").hp = 1
			JS.getp(action, "target").sethp(JS.div(JS.getp(action, "target").maxhp, 2))
			this_.add("-heal", JS.getp(action, "target"), JS.getp(action, "target").getHealth, "[from] move: Revival Blessing")
			JS.getp(action, "pokemon").side.removeSlotCondition(JS.getp(action, "pokemon"), "revivalblessing")
			break
		if _ft2 or JS.seq(_sw1, "scapegoat"):
			_ft2 = true
			action = action
			var percent = ((JS.div(JS.getp(action, "target").hp, JS.getp(action, "target").baseMaxhp)) * 100)
			JS.getp(action, "target").faint()
			if (percent > 66):
				this_.add("message", "Your courage will be greatly rewarded.")
				this_.boost({"atk": 4, "spa": 4, "spe": 4}, JS.getp(action, "pokemon"), JS.getp(action, "pokemon"), this_.dex.moves.get_("scapegoat"))
			elif (percent > 33):
				this_.add("message", "Your offering was accepted.")
				this_.boost({"atk": 3, "spa": 3, "spe": 3}, JS.getp(action, "pokemon"), JS.getp(action, "pokemon"), this_.dex.moves.get_("scapegoat"))
			else:
				this_.add("message", "Coward.")
				this_.boost({"atk": 2, "spa": 2, "spe": 2}, JS.getp(action, "pokemon"), JS.getp(action, "pokemon"), this_.dex.moves.get_("scapegoat"))
			this_.add(("c:|" + PSModGen9ssbScripts.getName(((JS.getp(action, "pokemon").illusion if (JS.getp(action, "pokemon").illusion) else JS.getp(action, "pokemon"))).name) + "|Don't worry, if this plan fails we can just blame " + JS.getp(action, "target").name))
			JS.getp(action, "pokemon").side.removeSlotCondition(JS.getp(action, "pokemon"), "scapegoat")
			break
		if _ft2 or JS.seq(_sw1, "runSwitch"):
			_ft2 = true
			this_.actions.runSwitch(JS.getp(action, "pokemon"))
			break
		if _ft2 or JS.seq(_sw1, "shift"):
			_ft2 = true
			if not (JS.getp(action, "pokemon").isActive):
				return false
			if JS.getp(action, "pokemon").fainted:
				return false
			this_.swapPosition(JS.getp(action, "pokemon"), 1)
			break
		if _ft2 or JS.seq(_sw1, "beforeTurn"):
			_ft2 = true
			this_.eachEvent("BeforeTurn")
			break
		if _ft2 or JS.seq(_sw1, "residual"):
			_ft2 = true
			this_.add("")
			this_.clearActiveMove(true)
			this_.updateSpeed()
			var _f12 = func(pokemon_2 = null):
				return [pokemon_2, pokemon_2.hp]
			residualPokemon = JS.map(this_.getAllActive(), _f12)
			this_.fieldEvent("Residual")
			this_.add("upkeep")
			break
		break
	if _cont3:
		pass
	var _it13 = this_.sides
	var _i14 = 0
	while _i14 < _it13.size():
		var side_3 = _it13[_i14]
		_i14 += 1
		var _it15 = side_3.active
		var _i16 = 0
		while _i16 < _it15.size():
			var pokemon_3 = _it15[_i16]
			_i16 += 1
			if pokemon_3.forceSwitchFlag:
				if JS.truthy(pokemon_3.hp):
					this_.actions.dragIn(pokemon_3.side, pokemon_3.position)
				pokemon_3.forceSwitchFlag = false
	this_.clearActiveMove()
	this_.resolveFaints()
	if this_.ended:
		return true
	if ((not (JS.truthy(this_.queue.peek()))) or ((((JS.to_num(this_.gen) <= 3)) and (JS.includes(["move", "residual"], JS.getp(this_.queue.peek(), "choice")))))):
		this_.checkFainted()
	elif (((JS.getp(action, "choice") == "megaEvo")) and (JS.seq(this_.gen, 7))):
		this_.eachEvent("Update")
		var _it17 = JS.iter(JS.entries_of(this_.queue.list))
		var _i18 = 0
		while _i18 < _it17.size():
			var _t19 = _it17[_i18]
			var i_2 = JS.getp(_t19, 0)
			var queuedAction = JS.getp(_t19, 1)
			_i18 += 1
			if ((JS.seq(JS.getp(queuedAction, "pokemon"), JS.getp(action, "pokemon"))) and ((JS.getp(queuedAction, "choice") == "move"))):
				JS.splice(this_.queue.list, i_2, 1, [])
				JS.setp(queuedAction, "mega", "done")
				this_.queue.insertChoice(queuedAction, true)
				break
		return false
	else:
		var _t20 = this_.queue.peek()
		if JS.seq((null if JS.nullish(_t20) else JS.getp(_t20, "choice")), "instaswitch"):
			return false
	if (((JS.to_num(this_.gen) >= 5)) and ((not (JS.getp(action, "choice") == "start")))):
		this_.eachEvent("Update")
		var _it21 = residualPokemon
		var _i22 = 0
		while _i22 < _it21.size():
			var _t23 = _it21[_i22]
			var pokemon_4 = JS.getp(_t23, 0)
			var originalHP = JS.getp(_t23, 1)
			_i22 += 1
			this_.runEvent("EmergencyExit", pokemon_4, null, null, originalHP)
	if (JS.getp(action, "choice") == "runSwitch"):
		this_.runEvent("EmergencyExit", JS.getp(action, "pokemon"), null, null, pokemonOriginalHP)
	var _f25 = func(side_4 = null):
		var _f24 = func(pokemon_5 = null):
			return ((pokemon_5) and (not (not (JS.truthy(pokemon_5.switchFlag)))))
		return JS.some(side_4.active, _f24)
	var switches = JS.map(this_.sides, _f25)
	var i_3 = 0
	while (i_3 < this_.sides.size()):
		var reviveSwitch = false
		if ((JS.getp(switches, i_3)) and (not (JS.truthy(this_.canSwitch(JS.getp(this_.sides, i_3)))))):
			var _it26 = JS.getp(this_.sides, i_3).active
			var _i27 = 0
			while _i27 < _it26.size():
				var pokemon_6 = _it26[_i27]
				_i27 += 1
				if ((JS.truthy(JS.getp(JS.getp(JS.getp(this_.sides, i_3).slotConditions, pokemon_6.position), "revivalblessing"))) or (JS.truthy(JS.getp(JS.getp(JS.getp(this_.sides, i_3).slotConditions, pokemon_6.position), "scapegoat")))):
					reviveSwitch = true
					continue
				pokemon_6.switchFlag = false
			if not (reviveSwitch):
				JS.setp(switches, i_3, false)
		elif JS.getp(switches, i_3):
			var _it28 = JS.getp(this_.sides, i_3).active
			var _i29 = 0
			while _i29 < _it28.size():
				var pokemon_7 = _it28[_i29]
				_i29 += 1
				if ((((((((JS.truthy(pokemon_7.hp)) and (JS.truthy(pokemon_7.switchFlag)))) and ((not JS.seq(pokemon_7.switchFlag, "revivalblessing"))))) and ((not JS.seq(pokemon_7.switchFlag, "scapegoat"))))) and (not (pokemon_7.skipPursuit))):
					this_.runEvent("BeforeSwitchOut", pokemon_7)
					pokemon_7.skipPursuit = true
					this_.resolveFaints()
					if this_.ended:
						return true
					if pokemon_7.fainted:
						var _f30 = func(sidePokemon = null):
							return ((sidePokemon) and (not (not (JS.truthy(sidePokemon.switchFlag)))))
						JS.setp(switches, i_3, JS.some(JS.getp(this_.sides, i_3).active, _f30))
		i_3 = i_3 + 1
	var _it31 = switches
	var _i32 = 0
	while _i32 < _it31.size():
		var playerSwitch = _it31[_i32]
		_i32 += 1
		if playerSwitch:
			this_.makeRequest("switch")
			return true
	if (JS.to_num(this_.gen) < 5):
		this_.eachEvent("Update")
	var _t36 = ((JS.to_num(this_.gen) >= 8))
	if _t36:
		var _t33 = this_.queue.peek()
		var _t35 = (JS.seq((null if JS.nullish(_t33) else JS.getp(_t33, "choice")), "move"))
		if not _t35:
			var _t34 = this_.queue.peek()
			_t35 = JS.seq((null if JS.nullish(_t34) else JS.getp(_t34, "choice")), "runDynamax")
		_t36 = _t35
	if _t36:
		this_.updateSpeed()
		var _it37 = this_.queue.list
		var _i38 = 0
		while _i38 < _it37.size():
			var queueAction = _it37[_i38]
			_i38 += 1
			if JS.getp(queueAction, "pokemon"):
				this_.getActionSpeed(queueAction)
		this_.queue.sort()
	return false

static func _actions_terastallize_6(this_, pokemon = null):
	if ((pokemon.illusion) and (JS.includes(["Ogerpon", "Terapagos"], JS.getp(pokemon.illusion.species, "baseSpecies")))):
		this_.battle.singleEvent("End", this_.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
	var type = pokemon.teraType
	this_.battle.add("-terastallize", pokemon, type)
	pokemon.terastallized = type
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.canTerastallize = JS.NULL
	pokemon.addedType = ""
	pokemon.knownType = true
	pokemon.apparentType = type
	if (JS.getp(pokemon.species, "baseSpecies") == "Ogerpon"):
		var tera = ("tealtera" if JS.seq(JS.getp(pokemon.species, "id"), "ogerpon") else "tera")
		pokemon.formeChange((JS.string(JS.getp(pokemon.species, "id")) + tera), JS.NULL, true)
	if (((JS.getp(pokemon.species, "name") == "Terapagos-Terastal")) and ((type == "Stellar"))):
		pokemon.formeChange("Terapagos-Stellar", JS.NULL, true)
	if ((not (pokemon.illusion)) and ((pokemon.name == "Neko"))):
		this_.battle.add(("c:|" + PSModGen9ssbScripts.getName("Neko") + "|Possible thermal failure if operation continues (Meow on fire ?)"))
	this_.battle.runEvent("AfterTerastallization", pokemon)

static func _actions_modifyDamage_7(this_, baseDamage = null, pokemon = null, target = null, move = null, suppressMessages = null):
	var tr_ = this_.battle.trunc
	if not (JS.getp(move, "type")):
		JS.setp(move, "type", "???")
	var type = JS.getp(move, "type")
	baseDamage = baseDamage + 2
	if JS.getp(move, "spreadHit"):
		var spreadModifier = (0.5 if (this_.battle.gameType == "freeforall") else 0.75)
		this_.battle.debug(("Spread modifier: " + JS.string(spreadModifier)))
		baseDamage = this_.battle.modify(baseDamage, spreadModifier)
	elif ((JS.seq(JS.getp(move, "multihitType"), "parentalbond")) and ((JS.to_num(JS.getp(move, "hit")) > 1))):
		var bondModifier = (0.25 if (((JS.to_num(this_.battle.gen) > 6)) and (not (pokemon.hasAbility("Almost Frosty")))) else 0.5)
		this_.battle.debug(("Parental Bond modifier: " + JS.string(bondModifier)))
		baseDamage = this_.battle.modify(baseDamage, bondModifier)
	baseDamage = this_.battle.priorityEvent("WeatherModifyDamage", pokemon, target, move, baseDamage)
	var isCrit = JS.getp(target.getMoveHitData(move), "crit")
	if isCrit:
		baseDamage = JS.invoke(tr_, [(baseDamage * ((JS.getp(move, "critModifier") if JS.truthy(JS.getp(move, "critModifier")) else ((1.5 if (JS.to_num(this_.battle.gen) >= 6) else 2)))))])
	else:
		if JS.seq(JS.getp(move, "id"), "megidolaon"):
			JS.del(move, "volatileStatus")
	baseDamage = this_.battle.randomizer(baseDamage)
	if (not (type == "???")):
		var stab = 1
		var isSTAB = ((((JS.getp(move, "forceSTAB")) or (pokemon.hasType(type)))) or (JS.includes(pokemon.getTypes(false, true), type)))
		if isSTAB:
			stab = 1.5
		if JS.seq(pokemon.terastallized, "Stellar"):
			if not (JS.includes(pokemon.stellarBoostedTypes, type)):
				stab = (2 if isSTAB else [4915, 4096])
				if not ((((JS.getp(pokemon.species, "name") == "Terapagos-Stellar")) or ((JS.getp(pokemon.species, "baseSpecies") == "Meloetta")))):
					pokemon.stellarBoostedTypes.append(type)
		else:
			if ((JS.seq(pokemon.terastallized, type)) and (JS.includes(pokemon.getTypes(false, true), type))):
				stab = 2
			stab = this_.battle.runEvent("ModifySTAB", pokemon, target, move, stab)
		baseDamage = this_.battle.modify(baseDamage, stab)
	var typeMod = target.runEffectiveness(move)
	typeMod = JS.call_fn(this_.battle.clampIntRange, this_.battle, [typeMod, -6, 6])
	JS.setp(target.getMoveHitData(move), "typeMod", typeMod)
	if (typeMod > 0):
		if not (suppressMessages):
			this_.battle.add("-supereffective", target)
		var i = 0
		while (i < typeMod):
			baseDamage = baseDamage * 2
			i = i + 1
	if (typeMod < 0):
		if not (suppressMessages):
			this_.battle.add("-resisted", target)
		var i_2 = 0
		while (i_2 > typeMod):
			baseDamage = JS.invoke(tr_, [JS.div(baseDamage, 2)])
			i_2 = i_2 - 1
	if ((isCrit) and (not (suppressMessages))):
		this_.battle.add("-crit", target)
	if ((((JS.seq(pokemon.status, "brn")) and ((JS.getp(move, "category") == "Physical")))) and (not (pokemon.hasAbility(["guts", "fortifiedmetal"])))):
		if (((JS.to_num(this_.battle.gen) < 6)) or ((not JS.seq(JS.getp(move, "id"), "facade")))):
			baseDamage = this_.battle.modify(baseDamage, 0.5)
	if ((JS.seq(this_.battle.gen, 5)) and (not (JS.truthy(baseDamage)))):
		baseDamage = 1
	baseDamage = this_.battle.runEvent("ModifyDamage", pokemon, target, move, baseDamage)
	var bypassProtect = JS.getp(target.getMoveHitData(move), "bypassProtect")
	if JS.truthy(bypassProtect):
		baseDamage = this_.battle.modify(baseDamage, 0.25)
		if (((not JS.seq(bypassProtect, true))) and ((JS.getp(bypassProtect, "effectType") == "Ability"))):
			this_.battle.add("-ability", pokemon, JS.getp(bypassProtect, "name"))
		this_.battle.add("-zbroken", target)
	if (((not JS.seq(this_.battle.gen, 5))) and (not (JS.truthy(baseDamage)))):
		return 1
	return JS.invoke(tr_, [baseDamage, 16])

static func _actions_switchIn_8(this_, pokemon = null, pos = null, sourceEffect = null, isDrag = null):
	if ((not (pokemon)) or (pokemon.isActive)):
		this_.battle.hint("A switch failed because the Pokémon trying to switch in is already in.")
		return false
	var side = pokemon.side
	if (pos >= side.active.size()):
		JS.throw_error(JS.error(("Invalid switch position " + JS.string(pos) + " / " + JS.string(side.active.size())), "Error"))
		return null
	var oldActive = JS.getp(side.active, pos)
	var unfaintedActive = (oldActive if JS.truthy((null if JS.nullish(oldActive) else oldActive.hp)) else JS.NULL)
	if unfaintedActive:
		oldActive.beingCalledBack = true
		var switchCopyFlag = false
		if ((JS.truthy(sourceEffect)) and ((JS.type_of(JS.getp((sourceEffect), "selfSwitch")) == "string"))):
			switchCopyFlag = JS.getp((sourceEffect), "selfSwitch")
		if ((not (oldActive.skipPursuit)) and (not (isDrag))):
			this_.battle.runEvent("BeforeSwitchOut", oldActive)
			if (JS.to_num(this_.battle.gen) >= 5):
				this_.battle.eachEvent("Update")
		oldActive.skipPursuit = false
		oldActive.pursuitActivated = false
		if not (JS.truthy(this_.battle.runEvent("SwitchOut", oldActive))):
			return false
		if not (JS.truthy(oldActive.hp)):
			return false
		oldActive.illusion = JS.NULL
		this_.battle.singleEvent("End", oldActive.getAbility(), oldActive.abilityState, oldActive)
		this_.battle.queue.cancelAction(oldActive)
		var newMove = JS.NULL
		if ((JS.seq(this_.battle.gen, 4)) and (JS.truthy(sourceEffect))):
			newMove = oldActive.lastMove
		if switchCopyFlag:
			pokemon.copyVolatileFrom(oldActive, switchCopyFlag)
		if JS.truthy(newMove):
			pokemon.lastMove = newMove
		oldActive.clearVolatile()
	if oldActive:
		oldActive.isActive = false
		oldActive.isStarted = false
		oldActive.usedItemThisTurn = false
		oldActive.statsRaisedThisTurn = false
		oldActive.statsLoweredThisTurn = false
		JS.del(oldActive.m, "usedPleek")
		JS.del(oldActive.m, "usedPlagiarism")
		oldActive.position = pokemon.position
		pokemon.position = pos
		JS.setp(side.pokemon, pokemon.position, pokemon)
		JS.setp(side.pokemon, oldActive.position, oldActive)
	pokemon.isActive = true
	JS.setp(side.active, pos, pokemon)
	pokemon.activeTurns = 0
	pokemon.activeMoveActions = 0
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		JS.setp(moveSlot, "used", false)
	this_.battle.runEvent("BeforeSwitchIn", pokemon)
	if JS.truthy(sourceEffect):
		this_.battle.add(("drag" if isDrag else "switch"), pokemon, pokemon.getFullDetails, ("[from] " + JS.string(sourceEffect)))
	else:
		this_.battle.add(("drag" if isDrag else "switch"), pokemon, pokemon.getFullDetails)
	pokemon.abilityState = this_.battle.initEffectState({"id": pokemon.ability, "target": pokemon})
	pokemon.itemState = this_.battle.initEffectState({"id": pokemon.item, "target": pokemon})
	pokemon.previouslySwitchedIn = JS.to_num(pokemon.previouslySwitchedIn) + 1
	if ((isDrag) and ((JS.to_num(this_.battle.gen) >= 5))):
		this_.runSwitch(pokemon)
	else:
		this_.battle.queue.insertChoice({"choice": "runSwitch", "pokemon": pokemon})
	return true

static func _actions_canTerastallize_9(this_, pokemon = null):
	if ((((((((((((((pokemon.terastallized) or (JS.getp(pokemon.species, "isMega")))) or (JS.getp(pokemon.species, "isPrimal")))) or ((JS.getp(pokemon.species, "forme") == "Ultra")))) or (JS.getp(pokemon.getItem(), "zMove")))) or (pokemon.canMegaEvo))) or (pokemon.side.canDynamaxNow()))) or ((not JS.seq(this_.dex.gen, 9)))):
		return JS.NULL
	if JS.seq(JS.getp(pokemon.baseSpecies, "id"), "arceus"):
		return JS.NULL
	return pokemon.teraType

static func _actions_runMegaEvo_10(this_, pokemon = null):
	var speciesid = (pokemon.canMegaEvo if (pokemon.canMegaEvo) else pokemon.canUltraBurst)
	if not (speciesid):
		return false
	if (((speciesid == "Trapinch")) and ((pokemon.name == "Arya"))):
		this_.battle.add(("c:|" + PSModGen9ssbScripts.getName("Arya") + "|Oh yeaaaaah!!!!! Finally??!! I can finally Mega-Evolve!!! Vamossss"))
	pokemon.formeChange(speciesid, pokemon.getItem(), true)
	if pokemon.canMegaEvo:
		pokemon.canMegaEvo = false
	else:
		pokemon.canUltraBurst = JS.NULL
	this_.battle.runEvent("AfterMega", pokemon)
	if ((JS.includes(["Arya"], pokemon.name)) and (not (pokemon.illusion))):
		this_.battle.add("-start", pokemon, "typechange", JS.join(pokemon.getTypes(true), "/"), "[silent]")
	this_.battle.add("-ability", pokemon, (JS.getp(pokemon.getAbility(), "name")))
	return true

static func _actions_canMegaEvo_11(this_, pokemon = null):
	var species = pokemon.baseSpecies
	var altForme = (this_.dex.species.get_(JS.getp(JS.getp(species, "otherFormes"), 0)) if JS.truthy(JS.getp(species, "otherFormes")) else JS.getp(species, "otherFormes"))
	var item = pokemon.getItem()
	if (((((((null if JS.nullish(altForme) else JS.getp(altForme, "isMega"))) and ((null if JS.nullish(altForme) else JS.getp(altForme, "requiredMove"))))) and (JS.includes(pokemon.baseMoves, JS.call_fn(this_.battle.toID, this_.battle, [JS.getp(altForme, "requiredMove")]))))) and (not (JS.getp(item, "zMove")))):
		return JS.getp(altForme, "name")
	if not (JS.truthy(JS.getp(item, "megaStone"))):
		return JS.NULL
	var megaEvolution = JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "baseSpecies"))
	return (megaEvolution if ((megaEvolution) and ((not JS.seq(megaEvolution, JS.getp(species, "name"))))) else JS.NULL)

static func _actions_canZMove_12(this_, pokemon = null):
	if ((JS.truthy(JS.getp(pokemon.m, "zMoveUsed"))) or (((pokemon.transformed) and (((((JS.getp(pokemon.species, "isMega")) or (JS.getp(pokemon.species, "isPrimal")))) or ((JS.getp(pokemon.species, "forme") == "Ultra"))))))):
		return null
	var item = pokemon.getItem()
	if not (JS.getp(item, "zMove")):
		return null
	if ((JS.truthy(JS.getp(item, "itemUser"))) and (not (JS.includes(JS.getp(item, "itemUser"), JS.getp(pokemon.species, "name"))))):
		return null
	var atLeastOne = false
	var mustStruggle = true
	var zMoves = []
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if (JS.to_num(JS.getp(moveSlot, "pp")) <= 0):
			zMoves.append(JS.NULL)
			continue
		if not (JS.getp(moveSlot, "disabled")):
			mustStruggle = false
		var move = this_.dex.moves.get_(JS.getp(moveSlot, "move"))
		var _t3 = this_.getZMove(move, pokemon, true)
		var zMoveName = (_t3 if (_t3) else "")
		if zMoveName:
			var zMove = this_.dex.moves.get_(zMoveName)
			if ((not (JS.getp(zMove, "isZ"))) and ((JS.getp(zMove, "category") == "Status"))):
				zMoveName = ("Z-" + zMoveName)
			zMoves.append({"move": zMoveName, "target": JS.getp(zMove, "target")})
		else:
			zMoves.append(JS.NULL)
		if zMoveName:
			atLeastOne = true
	if ((atLeastOne) and (not (mustStruggle))):
		return zMoves

static func _actions_getZMove_13(this_, move = null, pokemon = null, skipChecks = null):
	var item = pokemon.getItem()
	if not (skipChecks):
		if JS.truthy(JS.getp(pokemon.m, "zMoveUsed")):
			return null
		if not (JS.getp(item, "zMove")):
			return null
		if ((JS.truthy(JS.getp(item, "itemUser"))) and (not (JS.includes(JS.getp(item, "itemUser"), JS.getp(pokemon.species, "name"))))):
			return null
		var moveData = pokemon.getMoveData(move)
		if not (JS.truthy((null if JS.nullish(moveData) else JS.getp(moveData, "pp")))):
			return null
	if JS.seq(JS.getp(move, "name"), JS.getp(item, "zMoveFrom")):
		return JS.getp(item, "zMove")
	elif ((JS.seq(JS.getp(item, "zMove"), true)) and (JS.seq(JS.getp(move, "type"), JS.getp(item, "zMoveType")))):
		if (JS.getp(move, "category") == "Status"):
			return JS.getp(move, "name")
		elif JS.truthy((null if JS.nullish(JS.getp(move, "zMove")) else JS.getp(JS.getp(move, "zMove"), "basePower"))):
			return JS.getp(this_.Z_MOVES, JS.getp(move, "type"))

static func _actions_hitStepAccuracy_14(this_, targets = null, pokemon = null, move = null):
	var hitResults = []
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		this_.battle.activeTarget = target
		var accuracy = JS.getp(move, "accuracy")
		if JS.getp(move, "ohko"):
			if not (JS.truthy(target.isSemiInvulnerable())):
				accuracy = 30
				if ((((JS.seq(JS.getp(move, "ohko"), "Ice")) and ((JS.to_num(this_.battle.gen) >= 7)))) and (not (pokemon.hasType("Ice")))):
					accuracy = 20
				if ((((not (JS.truthy(JS.getp(target.volatiles, "dynamax")))) and ((JS.to_num(pokemon.level) >= JS.to_num(target.level))))) and (((JS.seq(JS.getp(move, "ohko"), true)) or (not (target.hasType(JS.getp(move, "ohko"))))))):
					accuracy = accuracy + ((pokemon.level - target.level))
				else:
					this_.battle.add("-immune", target, "[ohko]")
					JS.setp(hitResults, i, false)
					continue
		else:
			accuracy = this_.battle.runEvent("ModifyAccuracy", target, pokemon, move, accuracy)
			if (not JS.seq(accuracy, true)):
				var boost = 0
				if not (JS.getp(move, "ignoreAccuracy")):
					var boosts = this_.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
					boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "accuracy"), -6, 6])
				if not (JS.getp(move, "ignoreEvasion")):
					var boosts_2 = this_.battle.runEvent("ModifyBoost", target, JS.NULL, JS.NULL, JS.merge([target.boosts]))
					boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [(boost - JS.to_num(JS.getp(boosts_2, "evasion"))), -6, 6])
				if (boost > 0):
					accuracy = JS.call_fn(this_.battle.trunc, this_.battle, [JS.div((accuracy * ((3 + boost))), 3)])
				elif (boost < 0):
					accuracy = JS.call_fn(this_.battle.trunc, this_.battle, [JS.div((accuracy * 3), ((3 - boost)))])
		if ((((JS.getp(move, "alwaysHit")) or (((((JS.seq(JS.getp(move, "id"), "toxic")) and ((JS.to_num(this_.battle.gen) >= 8)))) and (pokemon.hasType("Poison")))))) or ((((((JS.getp(move, "target") == "self")) and ((JS.getp(move, "category") == "Status")))) and (not (JS.truthy(target.isSemiInvulnerable())))))):
			accuracy = true
		else:
			accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
		if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 100)))):
			if JS.getp(move, "smartTarget"):
				JS.setp(move, "smartTarget", false)
			else:
				if pokemon.hasAbility("misspelled"):
					var typoedMove = (((JS.char_at(JS.getp(move, "name"), 0) + JS.char_at(JS.getp(move, "name"), 2)) + JS.char_at(JS.getp(move, "name"), 1)) + JS.str_slice(JS.getp(move, "name"), 3))
					var logEntries = JS.split(JS.getp(this_.battle.log, this_.battle.lastMoveLine), "|")
					JS.setp(logEntries, 3, typoedMove)
					JS.setp(this_.battle.log, this_.battle.lastMoveLine, JS.join(logEntries, "|"))
					this_.battle.attrLastMove("[still]")
					this_.battle.add("-message", "But it was misspelled!")
				else:
					if not (JS.getp(move, "spreadHit")):
						this_.battle.attrLastMove("[miss]")
					this_.battle.add("-miss", pokemon, target)
			if ((((not (JS.getp(move, "ohko"))) and (pokemon.hasItem("blunderpolicy")))) and (pokemon.useItem())):
				this_.battle.boost({"spe": 2}, pokemon)
			JS.setp(hitResults, i, false)
			continue
		JS.setp(hitResults, i, true)
	return hitResults

static func _actions_runMove_15(this_, moveOrMoveName = null, pokemon = null, targetLoc = null, options = null):
	pokemon.activeMoveActions = JS.to_num(pokemon.activeMoveActions) + 1
	var zMove = (null if JS.nullish(options) else JS.getp(options, "zMove"))
	var maxMove = (null if JS.nullish(options) else JS.getp(options, "maxMove"))
	var externalMove = (null if JS.nullish(options) else JS.getp(options, "externalMove"))
	var originalTarget = (null if JS.nullish(options) else JS.getp(options, "originalTarget"))
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var _t1 = (maxMove if (maxMove) else zMove)
	var target = this_.battle.getTarget(pokemon, (_t1 if (_t1) else moveOrMoveName), targetLoc, originalTarget)
	var baseMove = this_.dex.getActiveMove(moveOrMoveName)
	var priority = JS.getp(baseMove, "priority")
	var pranksterBoosted = JS.getp(baseMove, "pranksterBoosted")
	if (((((((not JS.seq(JS.getp(baseMove, "id"), "struggle"))) and (not (zMove)))) and (not (maxMove)))) and (not (externalMove))):
		var changedMove = this_.battle.runEvent("OverrideAction", pokemon, target, baseMove)
		if ((JS.truthy(changedMove)) and ((not JS.seq(changedMove, true)))):
			baseMove = this_.dex.getActiveMove(changedMove)
			JS.setp(baseMove, "priority", priority)
			if pranksterBoosted:
				JS.setp(baseMove, "pranksterBoosted", pranksterBoosted)
			target = this_.battle.getRandomTarget(pokemon, baseMove)
	var move = baseMove
	if zMove:
		move = this_.getActiveZMove(baseMove, pokemon)
	elif maxMove:
		move = this_.getActiveMaxMove(baseMove, pokemon)
	JS.setp(move, "isExternal", externalMove)
	this_.battle.setActiveMove(move, pokemon, target)
	var willTryMove = this_.battle.runEvent("BeforeMove", pokemon, target, move)
	if not (JS.truthy(willTryMove)):
		this_.battle.runEvent("MoveAborted", pokemon, target, move)
		this_.battle.clearActiveMove(true)
		pokemon.moveThisTurnResult = willTryMove
		return null
	if JS.truthy(JS.getp(move, "beforeMoveCallback")):
		if JS.call_fn(JS.getp(move, "beforeMoveCallback"), this_.battle, [pokemon, target, move]):
			this_.battle.clearActiveMove(true)
			pokemon.moveThisTurnResult = false
			return null
	pokemon.lastDamage = 0
	var lockedMove = null
	if not (externalMove):
		lockedMove = this_.battle.runEvent("LockMove", pokemon)
		if JS.seq(lockedMove, true):
			lockedMove = false
		if not (JS.truthy(lockedMove)):
			if ((not (JS.truthy(pokemon.deductPP(baseMove, JS.NULL, target)))) and ((not JS.seq(JS.getp(move, "id"), "struggle")))):
				this_.battle.add("cant", pokemon, "nopp", move)
				this_.battle.clearActiveMove(true)
				pokemon.moveThisTurnResult = false
				return null
		else:
			sourceEffect = this_.dex.conditions.get_("lockedmove")
		pokemon.moveUsed(move, targetLoc)
	var noLock = ((not JS.truthy(JS.getp(pokemon.volatiles, "lockedmove"))) if (externalMove) else externalMove)
	if zMove:
		if pokemon.illusion:
			this_.battle.singleEvent("End", this_.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
		this_.battle.add("-zpower", pokemon)
		JS.setp(pokemon.m, "zMoveUsed", true)
	var oldActiveMove = move
	var moveDidSomething = this_.useMove(baseMove, pokemon, {"target": target, "sourceEffect": sourceEffect, "zMove": zMove, "maxMove": maxMove})
	this_.battle.lastSuccessfulMoveThisTurn = ((JS.NULL if JS.nullish((null if JS.nullish(this_.battle.activeMove) else JS.getp(this_.battle.activeMove, "id"))) else (null if JS.nullish(this_.battle.activeMove) else JS.getp(this_.battle.activeMove, "id"))) if JS.truthy(moveDidSomething) else JS.NULL)
	if JS.truthy(this_.battle.activeMove):
		move = this_.battle.activeMove
	this_.battle.singleEvent("AfterMove", move, JS.NULL, pokemon, target, move)
	this_.battle.runEvent("AfterMove", pokemon, target, move)
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "dance"))) and (JS.truthy(moveDidSomething)))) and (not (JS.getp(move, "isExternal")))):
		var dancers = []
		var _it2 = this_.battle.getAllActive()
		var _i3 = 0
		while _i3 < _it2.size():
			var currentPoke = _it2[_i3]
			_i3 += 1
			if JS.seq(pokemon, currentPoke):
				continue
			if ((currentPoke.hasAbility(["dancer", "virtualidol"])) and (not (JS.truthy(currentPoke.isSemiInvulnerable())))):
				dancers.append(currentPoke)
		var _f5 = func(a = null, b = null):
			var _t4 = (-((JS.to_num(JS.getp(b.storedStats, "spe")) - JS.to_num(JS.getp(a.storedStats, "spe")))))
			return (_t4 if JS.truthy(_t4) else (JS.getp(b.abilityState, "effectOrder") - JS.getp(a.abilityState, "effectOrder")))
		JS.sort(dancers, _f5)
		var targetOf1stDance = this_.battle.activeTarget
		var _it6 = dancers
		var _i7 = 0
		while _i7 < _it6.size():
			var dancer = _it6[_i7]
			_i7 += 1
			if this_.battle.resolveFaints():
				break
			if dancer.fainted:
				continue
			this_.battle.add("-activate", dancer, ("ability: " + JS.getp(dancer.getAbility(), "name")))
			var dancersTarget = (targetOf1stDance if ((not (targetOf1stDance.isAlly(dancer))) and (pokemon.isAlly(dancer))) else pokemon)
			var dancersTargetLoc = dancer.getLocOf(dancersTarget)
			this_.runMove(JS.getp(move, "id"), dancer, dancersTargetLoc, {"sourceEffect": dancer.getAbility(), "externalMove": true})
	if ((noLock) and (JS.truthy(JS.getp(pokemon.volatiles, "lockedmove")))):
		JS.del(pokemon.volatiles, "lockedmove")
	this_.battle.resolveFaints()
	this_.battle.checkWin()
	if (JS.to_num(this_.battle.gen) <= 4):
		this_.battle.activeMove = oldActiveMove

static func _actions_hitStepMoveHitLoop_16(this_, targets = null, pokemon = null, move = null):
	var damage = []
	var _it1 = JS.iter(range(targets.size()))
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		JS.setp(damage, i, 0)
	JS.setp(move, "totalDamage", 0)
	pokemon.lastDamage = 0
	var targetHits = (JS.getp(move, "multihit") if JS.truthy(JS.getp(move, "multihit")) else 1)
	if (targetHits is Array):
		if ((JS.seq(JS.getp(targetHits, 0), 2)) and (JS.seq(JS.getp(targetHits, 1), 5))):
			if (JS.to_num(this_.battle.gen) >= 5):
				targetHits = this_.battle.sample([2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 5, 5, 5])
				if (((targetHits < 4)) and (pokemon.hasItem("loadeddice"))):
					targetHits = (5 - this_.battle.random(2))
			else:
				targetHits = this_.battle.sample([2, 2, 2, 3, 3, 3, 4, 5])
		else:
			targetHits = this_.battle.random(JS.getp(targetHits, 0), JS.add(JS.getp(targetHits, 1), 1))
	if ((JS.seq(targetHits, 10)) and (pokemon.hasItem("loadeddice"))):
		targetHits = targetHits - this_.battle.random(7)
	targetHits = JS.floor_(targetHits)
	var nullDamage = true
	var moveDamage = []
	var isSleepUsable = (JS.getp(move, "sleepUsable") if (JS.getp(move, "sleepUsable")) else JS.getp(this_.dex.moves.get_(JS.getp(move, "sourceEffect")), "sleepUsable"))
	var targetsCopy = JS.arr_slice(targets, 0)
	var hit = null
	hit = 1
	while (hit <= targetHits):
		if JS.includes(damage, false):
			break
		if (((((hit > 1)) and (JS.seq(pokemon.status, "slp")))) and (((not (isSleepUsable)) or (JS.seq(this_.battle.gen, 4))))):
			break
		var _f3 = func(target = null):
			return (not JS.truthy((null if JS.nullish(target) else target.hp)))
		if JS.every(targets, _f3):
			break
		JS.setp(move, "hit", hit)
		if ((JS.getp(move, "smartTarget")) and ((targets.size() > 1))):
			targetsCopy = [JS.getp(targets, (hit - 1))]
			damage = [JS.getp(damage, (hit - 1))]
		else:
			targetsCopy = JS.arr_slice(targets, 0)
		var target_2 = JS.getp(targetsCopy, 0)
		if ((target_2) and ((JS.type_of(JS.getp(move, "smartTarget")) == "boolean"))):
			if (hit > 1):
				this_.battle.addMove("-anim", pokemon, JS.getp(move, "name"), target_2)
			else:
				this_.battle.retargetLastMove(target_2)
		if ((((target_2) and (JS.getp(move, "multiaccuracy")))) and ((hit > 1))):
			var accuracy = JS.getp(move, "accuracy")
			var boostTable = [1, JS.div(4, 3), JS.div(5, 3), 2, JS.div(7, 3), JS.div(8, 3), 3]
			if (not JS.seq(accuracy, true)):
				if not (JS.getp(move, "ignoreAccuracy")):
					var boosts = this_.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
					var boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "accuracy"), -6, 6])
					if (boost > 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, boost))
					else:
						accuracy = JS.div(accuracy, JS.getp(boostTable, (-boost)))
				if not (JS.getp(move, "ignoreEvasion")):
					var boosts_2 = this_.battle.runEvent("ModifyBoost", target_2, JS.NULL, JS.NULL, JS.merge([target_2.boosts]))
					var boost_2 = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts_2, "evasion"), -6, 6])
					if (boost_2 > 0):
						accuracy = JS.div(accuracy, JS.getp(boostTable, boost_2))
					elif (boost_2 < 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, (-boost_2)))
			accuracy = this_.battle.runEvent("ModifyAccuracy", target_2, pokemon, move, accuracy)
			if not (JS.getp(move, "alwaysHit")):
				accuracy = this_.battle.runEvent("Accuracy", target_2, pokemon, move, accuracy)
				if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 100)))):
					break
		var moveData = move
		if not (JS.truthy(JS.getp(moveData, "flags"))):
			JS.setp(moveData, "flags", {})
		var moveDamageThisHit = null
		var _t4 = this_.spreadMoveHit(targetsCopy, pokemon, move, moveData)
		moveDamageThisHit = JS.getp(_t4, 0)
		targetsCopy = JS.getp(_t4, 1)
		if JS.getp(move, "smartTarget"):
			JS.push(moveDamage, JS.iter(moveDamageThisHit))
		else:
			moveDamage = moveDamageThisHit
		var _f5 = func(val = null):
			return (not JS.seq(val, false))
		if not (JS.some(moveDamage, _f5)):
			break
		nullDamage = false
		var _it6 = JS.iter(JS.entries_of(moveDamage))
		var _i7 = 0
		while _i7 < _it6.size():
			var _t8 = _it6[_i7]
			var i_2 = JS.getp(_t8, 0)
			var md = JS.getp(_t8, 1)
			_i7 += 1
			if ((JS.getp(move, "smartTarget")) and ((not JS.seq(i_2, (hit - 1))))):
				continue
			JS.setp(damage, i_2, (0 if ((JS.seq(md, true)) or (not (JS.truthy(md)))) else md))
			JS.setp(move, "totalDamage", JS.getp(move, "totalDamage") + JS.getp(damage, i_2))
		this_.battle.eachEvent("Update")
		if ((not (JS.truthy(pokemon.hp))) and (JS.seq(targets.size(), 1))):
			hit = hit + 1
			break
		hit = hit + 1
	if JS.seq(hit, 1):
		return JS.fill(damage, false)
	if nullDamage:
		JS.fill(damage, false)
	this_.battle.resolveFaints({"checkWin": (not JS.truthy(pokemon.hp))})
	if ((JS.truthy(JS.getp(move, "multihit"))) and ((not (JS.type_of(JS.getp(move, "smartTarget")) == "boolean")))):
		this_.battle.add("-hitcount", JS.getp(targets, 0), (hit - 1))
	if JS.truthy(JS.getp(move, "totalDamage")):
		this_.applyRecoilDamage(JS.getp(move, "totalDamage"), move, pokemon)
	if JS.getp(move, "smartTarget"):
		targetsCopy = JS.arr_slice(targets, 0)
	var _it9 = JS.iter(JS.entries_of(targetsCopy))
	var _i10 = 0
	while _i10 < _it9.size():
		var _t11 = _it9[_i10]
		var i_3 = JS.getp(_t11, 0)
		var target_3 = JS.getp(_t11, 1)
		_i10 += 1
		if ((target_3) and ((not JS.seq(pokemon, target_3)))):
			target_3.gotAttacked(move, JS.getp(moveDamage, i_3), pokemon)
			if (JS.type_of(JS.getp(moveDamage, i_3)) == "number"):
				target_3.timesAttacked = target_3.timesAttacked + (1 if JS.getp(move, "smartTarget") else (hit - 1))
	if ((JS.getp(move, "ohko")) and (not (JS.truthy(JS.getp(targets, 0).hp)))):
		this_.battle.add("-ohko")
	var _f12 = func(val_2 = null):
		return ((not (not (JS.truthy(val_2)))) or (JS.seq(val_2, 0)))
	if not (JS.some(damage, _f12)):
		return damage
	this_.battle.eachEvent("Update")
	if not (this_.battle.suppressingSecondaries()):
		var _f13 = func(val_3 = null):
			return (not not (val_3))
		this_.afterMoveSecondaryEvent(JS.filter(targetsCopy, _f13), pokemon, move)
		var _it14 = JS.iter(JS.entries_of(damage))
		var _i15 = 0
		while _i15 < _it14.size():
			var _t16 = _it14[_i15]
			var i_4 = JS.getp(_t16, 0)
			var d = JS.getp(_t16, 1)
			_i15 += 1
			var curDamage = (JS.getp(move, "totalDamage") if JS.seq(targets.size(), 1) else d)
			if (((JS.type_of(curDamage) == "number")) and (JS.truthy(JS.getp(targets, i_4).hp))):
				var targetHPBeforeDamage = (((JS.getp(targets, i_4).hurtThisTurn if JS.truthy(JS.getp(targets, i_4).hurtThisTurn) else 0)) + curDamage)
				this_.battle.runEvent("EmergencyExit", JS.getp(targets, i_4), pokemon, null, targetHPBeforeDamage)
	return damage

static func _actions_hitStepTryImmunity_17(this_, targets = null, pokemon = null, move = null):
	var hitResults = []
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		if (((((((JS.to_num(this_.battle.gen) >= 6)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "powder"))))) and ((not JS.seq(target, pokemon))))) and (not (this_.dex.getImmunity("powder", target)))):
			this_.battle.debug("natural powder immunity")
			this_.battle.add("-immune", target)
			JS.setp(hitResults, i, false)
		elif not (JS.truthy(this_.battle.singleEvent("TryImmunity", move, {}, target, pokemon, move))):
			this_.battle.add("-immune", target)
			JS.setp(hitResults, i, false)
		elif (((((((((JS.to_num(this_.battle.gen) >= 7)) and (JS.getp(move, "pranksterBoosted")))) and (((((((pokemon.hasAbility("prankster")) or (pokemon.hasAbility("youkaiofthedusk")))) or (JS.truthy(JS.getp(pokemon.volatiles, "irpachuza"))))) or (pokemon.hasAbility("neverendingfhunt")))))) and (not (JS.getp(targets, i).isAlly(pokemon))))) and (not (this_.dex.getImmunity("prankster", target)))):
			this_.battle.debug("natural prankster immunity")
			if not (target.illusion):
				this_.battle.hint("Since gen 7, Dark is immune to Prankster moves.")
			this_.battle.add("-immune", target)
			JS.setp(hitResults, i, false)
		else:
			JS.setp(hitResults, i, true)
	return hitResults

static func _actions_spreadMoveHit_18(this_, targets = null, pokemon = null, moveOrMoveName = null, hitEffect = null, isSecondary = null, isSelf = null):
	var target = JS.getp(targets, 0)
	var damage = []
	var _it1 = JS.iter(range(targets.size()))
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		JS.setp(damage, i, true)
	var move = this_.dex.getActiveMove(moveOrMoveName)
	var hitResult = true
	var moveData = (hitEffect if JS.truthy(hitEffect) else move)
	if not (JS.truthy(JS.getp(moveData, "flags"))):
		JS.setp(moveData, "flags", {})
	if (((JS.getp(move, "target") == "all")) and (not (isSelf))):
		hitResult = this_.battle.singleEvent("TryHitField", moveData, {}, (target if (target) else JS.NULL), pokemon, move)
	elif (((((((JS.getp(move, "target") == "foeSide")) or ((JS.getp(move, "target") == "allySide")))) or ((JS.getp(move, "target") == "allyTeam")))) and (not (isSelf))):
		hitResult = this_.battle.singleEvent("TryHitSide", moveData, {}, (target if (target) else JS.NULL), pokemon, move)
	elif target:
		hitResult = this_.battle.singleEvent("TryHit", moveData, {}, target, pokemon, move)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			this_.battle.add("-fail", pokemon)
			this_.battle.attrLastMove("[still]")
		return [[false], targets]
	if ((not (isSecondary)) and (not (isSelf))):
		if (((((((not (JS.getp(move, "target") == "all"))) and ((not (JS.getp(move, "target") == "allyTeam"))))) and ((not (JS.getp(move, "target") == "allySide"))))) and ((not (JS.getp(move, "target") == "foeSide")))):
			damage = this_.tryPrimaryHitEvent(damage, targets, pokemon, move, moveData, isSecondary)
	var _it3 = JS.iter(range(targets.size()))
	var _i4 = 0
	while _i4 < _it3.size():
		var i_2 = _it3[_i4]
		_i4 += 1
		if JS.seq(JS.getp(damage, i_2), this_.battle.HIT_SUBSTITUTE):
			JS.setp(damage, i_2, true)
			JS.setp(targets, i_2, JS.NULL)
		if ((((JS.getp(targets, i_2)) and (isSecondary))) and (not (JS.truthy(JS.getp(moveData, "self"))))):
			JS.setp(damage, i_2, true)
		if not (JS.truthy(JS.getp(damage, i_2))):
			JS.setp(targets, i_2, false)
	damage = this_.getSpreadDamage(damage, targets, pokemon, move, moveData, isSecondary, isSelf)
	var _it5 = JS.iter(range(targets.size()))
	var _i6 = 0
	while _i6 < _it5.size():
		var i_3 = _it5[_i6]
		_i6 += 1
		if JS.seq(JS.getp(damage, i_3), false):
			JS.setp(targets, i_3, false)
	damage = this_.battle.spreadDamage(damage, targets, pokemon, move)
	var _it7 = JS.iter(range(targets.size()))
	var _i8 = 0
	while _i8 < _it7.size():
		var i_4 = _it7[_i8]
		_i8 += 1
		if JS.seq(JS.getp(damage, i_4), false):
			JS.setp(targets, i_4, false)
	damage = this_.runMoveEffects(damage, targets, pokemon, move, moveData, isSecondary, isSelf)
	var _it9 = JS.iter(range(targets.size()))
	var _i10 = 0
	while _i10 < _it9.size():
		var i_5 = _it9[_i10]
		_i10 += 1
		if ((not (JS.truthy(JS.getp(damage, i_5)))) and ((not JS.seq(JS.getp(damage, i_5), 0)))):
			JS.setp(targets, i_5, false)
	var activeTarget = this_.battle.activeTarget
	if ((JS.truthy(JS.getp(moveData, "self"))) and (not (JS.getp(move, "selfDropped")))):
		this_.selfDrops(targets, pokemon, move, moveData, isSecondary)
	if JS.truthy(JS.getp(moveData, "secondaries")):
		this_.secondaries(targets, pokemon, move, moveData, isSelf)
	this_.battle.activeTarget = activeTarget
	if JS.getp(moveData, "forceSwitch"):
		damage = this_.forceSwitch(damage, targets, pokemon, move)
	var _it11 = JS.iter(range(targets.size()))
	var _i12 = 0
	while _i12 < _it11.size():
		var i_6 = _it11[_i12]
		_i12 += 1
		if ((not (JS.truthy(JS.getp(damage, i_6)))) and ((not JS.seq(JS.getp(damage, i_6), 0)))):
			JS.setp(targets, i_6, false)
	var damagedTargets = []
	var damagedDamage = []
	var _it13 = JS.iter(JS.entries_of(targets))
	var _i14 = 0
	while _i14 < _it13.size():
		var _t15 = _it13[_i14]
		var i_7 = JS.getp(_t15, 0)
		var t = JS.getp(_t15, 1)
		_i14 += 1
		if (((JS.type_of(JS.getp(damage, i_7)) == "number")) and (t)):
			damagedTargets.append(t)
			damagedDamage.append(JS.getp(damage, i_7))
	var pokemonOriginalHP = pokemon.hp
	if ((((JS.truthy(damagedDamage.size())) and (not (isSecondary)))) and (not (isSelf))):
		this_.battle.runEvent("DamagingHit", damagedTargets, pokemon, move, damagedDamage)
		if JS.truthy(JS.getp(moveData, "onAfterHit")):
			var _it16 = damagedTargets
			var _i17 = 0
			while _i17 < _it16.size():
				var t_2 = _it16[_i17]
				_i17 += 1
				this_.battle.singleEvent("AfterHit", moveData, {}, t_2, pokemon, move)
		this_.battle.runEvent("EmergencyExit", pokemon, null, null, pokemonOriginalHP)
	return [damage, targets]

static func _pokemon_isGrounded_19(this_, negateImmunity = null):
	if JS.has_key(this_.battle.field.pseudoWeather, "gravity"):
		return true
	if ((JS.has_key(this_.volatiles, "ingrain")) and ((JS.to_num(this_.battle.gen) >= 4))):
		return true
	if JS.has_key(this_.volatiles, "smackdown"):
		return true
	var item = (("" if this_.ignoringItem() else this_.item))
	if JS.seq(item, "ironball"):
		return true
	if ((((not (negateImmunity)) and (this_.hasType("Flying")))) and (not (((this_.hasType("???")) and (JS.has_key(this_.volatiles, "roost")))))):
		return false
	if ((this_.hasAbility(["levitate", "eelevate"])) and (not (this_.battle.suppressingAbility(this_)))):
		return JS.NULL
	if JS.has_key(this_.volatiles, "magnetrise"):
		return false
	if JS.has_key(this_.volatiles, "riseabove"):
		return false
	if JS.has_key(this_.volatiles, "telekinesis"):
		return false
	return (not JS.seq(item, "airballoon"))

static func _pokemon_effectiveWeather_20(this_):
	var weather = this_.battle.field.effectiveWeather()
	var _sw1 = weather
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "raindance") or JS.seq(_sw1, "desolateland") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge"):
		if this_.hasItem("utilityumbrella"):
			return ""
	return weather

static func _pokemon_getMoveTargets_21(this_, move = null, target = null):
	var targets = []
	var _sw1 = JS.getp(move, "target")
	var _ft2 = false
	var _cont3 = false
	while true:
		if _ft2 or JS.seq(_sw1, "all") or JS.seq(_sw1, "foeSide") or JS.seq(_sw1, "allySide") or JS.seq(_sw1, "allyTeam"):
			_ft2 = true
			if not (JS.getp(move, "target").begins_with("foe")):
				JS.push(targets, JS.iter(this_.alliesAndSelf()))
			if not (JS.getp(move, "target").begins_with("ally")):
				JS.push(targets, JS.iter(this_.foes(true)))
			if ((JS.truthy(targets.size())) and (not (JS.includes(targets, target)))):
				this_.battle.retargetLastMove(JS.getp(targets, (targets.size() - 1)))
			break
		if _ft2 or JS.seq(_sw1, "allAdjacent"):
			_ft2 = true
			JS.push(targets, JS.iter(this_.adjacentAllies()))
		if _ft2 or JS.seq(_sw1, "allAdjacentFoes"):
			_ft2 = true
			JS.push(targets, JS.iter(this_.adjacentFoes()))
			if ((JS.truthy(targets.size())) and (not (JS.includes(targets, target)))):
				this_.battle.retargetLastMove(JS.getp(targets, (targets.size() - 1)))
			break
		if _ft2 or JS.seq(_sw1, "allies"):
			_ft2 = true
			targets = this_.alliesAndSelf()
			break
		if _ft2 or true:
			_ft2 = true
			var selectedTarget = target
			if ((not (target)) or (((((target.fainted) and (not (target.isAlly(this_))))) and ((not (this_.battle.gameType == "freeforall")))))):
				var possibleTarget = this_.battle.getRandomTarget(this_, move)
				if not (possibleTarget):
					return {"targets": [], "pressureTargets": []}
				target = possibleTarget
			if (((JS.to_num(this_.battle.activePerHalf) > 1)) and (not (JS.getp(move, "tracksTarget")))):
				var _t4 = ((not JS.truthy(JS.getp(this_.volatiles, "twoturnmove"))) if JS.truthy(JS.getp(JS.getp(move, "flags"), "charge")) else JS.getp(JS.getp(move, "flags"), "charge"))
				var _t5 = ((not ((JS.call_method(JS.getp(move, "id"), "startsWith", ["solarb"])) and (JS.includes(["sunnyday", "desolateland"], this_.effectiveWeather(move))))) if (_t4) else _t4)
				var _t6 = ((not ((JS.seq(JS.getp(move, "id"), "fruitfullongbow")) and (JS.includes(["sunnyday", "desolateland"], this_.effectiveWeather(move))))) if (_t5) else _t5)
				var _t7 = ((not ((JS.seq(JS.getp(move, "id"), "praisethemoon")) and (this_.battle.field.getPseudoWeather("gravity")))) if (_t6) else _t6)
				var _t8 = ((not ((JS.seq(JS.getp(move, "id"), "electroshot")) and (JS.includes(["stormsurge", "raindance", "primordialsea"], this_.effectiveWeather(move))))) if (_t7) else _t7)
				var isCharging = ((not ((this_.hasItem("powerherb")) and ((not JS.seq(JS.getp(move, "id"), "skydrop"))))) if (_t8) else _t8)
				if not (isCharging):
					target = this_.battle.priorityEvent("RedirectTarget", this_, this_, move, target)
			if JS.getp(move, "smartTarget"):
				targets = this_.getSmartTargets(target, move)
				target = JS.getp(targets, 0)
			else:
				targets.append(target)
			if ((target.fainted) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))):
				return {"targets": [], "pressureTargets": []}
			if (not JS.seq(selectedTarget, target)):
				this_.battle.retargetLastMove(target)
		break
	if _cont3:
		pass
	var pressureTargets = targets
	if (JS.getp(move, "target") == "foeSide"):
		pressureTargets = []
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "mustpressure")):
		pressureTargets = this_.foes()
	return {"targets": targets, "pressureTargets": pressureTargets}

static func _side_getChoice_22(this_):
	var _f1 = func(action = null):
		return (JS.getp(action, "choice") == "team")
	if (((JS.getp(this_.choice, "actions").size() > 1)) and (JS.every(JS.getp(this_.choice, "actions"), _f1))):
		var _f2 = func(action_2 = null):
			return (JS.getp(action_2, "pokemon").position + 1)
		return ("team " + JS.join(JS.map(JS.getp(this_.choice, "actions"), _f2), ", "))
	var _f4 = func(action_3 = null):
		var _sw3 = JS.getp(action_3, "choice")
		if JS.seq(_sw3, "move"):
			var details = ""
			if ((JS.truthy(JS.getp(action_3, "targetLoc"))) and ((this_.active.size() > 1))):
				details = details + (" " + ("+" if (JS.to_num(JS.getp(action_3, "targetLoc")) > 0) else "") + JS.string(JS.getp(action_3, "targetLoc")))
			if JS.getp(action_3, "mega"):
				details = details + ((" ultra" if JS.seq(JS.getp(action_3, "pokemon").item, "ultranecroziumz") else " mega"))
			if JS.getp(action_3, "megax"):
				details = details + " megax"
			if JS.getp(action_3, "megay"):
				details = details + " megay"
			if JS.getp(action_3, "zmove"):
				details = details + " zmove"
			if JS.getp(action_3, "maxMove"):
				details = details + " dynamax"
			if JS.getp(action_3, "terastallize"):
				details = details + " terastallize"
			return ("move " + JS.getp(action_3, "moveid") + details)
		elif JS.seq(_sw3, "switch") or JS.seq(_sw3, "instaswitch") or JS.seq(_sw3, "revivalblessing") or JS.seq(_sw3, "scapegoat"):
			return ("switch " + JS.string((JS.getp(action_3, "target").position + 1)))
		elif JS.seq(_sw3, "team"):
			return ("team " + JS.string((JS.getp(action_3, "pokemon").position + 1)))
		else:
			return JS.getp(action_3, "choice")
	return JS.join(JS.map(JS.getp(this_.choice, "actions"), _f4), ", ")

static func _side_chooseSwitch_23(this_, slotText = null):
	if (((not (this_.requestState == "move"))) and ((not (this_.requestState == "switch")))):
		return this_.emitChoiceError(("Can't switch: You need a " + this_.requestState + " response"))
	var index = this_.getChoiceIndex()
	if (index >= this_.active.size()):
		if (this_.requestState == "switch"):
			return this_.emitChoiceError("Can't switch: You sent more switches than Pokémon that need to switch")
		return this_.emitChoiceError("Can't switch: You sent more choices than unfainted Pokémon")
	var pokemon = JS.getp(this_.active, index)
	var slot = null
	if not (slotText):
		if (not (this_.requestState == "switch")):
			return this_.emitChoiceError("Can't switch: You need to select a Pokémon to switch in")
		if JS.truthy(JS.getp(JS.getp(this_.slotConditions, pokemon.position), "revivalblessing")):
			slot = 0
			while not (JS.getp(this_.pokemon, slot).fainted):
				slot = slot + 1
		else:
			if not (JS.truthy(JS.getp(this_.choice, "forcedSwitchesLeft"))):
				return this_.choosePass()
			slot = this_.active.size()
			while ((JS.getp(this_.choice, "switchIns").has(slot)) or (JS.getp(this_.pokemon, slot).fainted)):
				slot = slot + 1
	else:
		slot = (JS.parse_int(slotText) - 1)
	if ((JS.is_nan_(slot)) or ((slot < 0))):
		slot = -1
		var _it1 = JS.iter(JS.entries_of(this_.pokemon))
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var i = JS.getp(_t3, 0)
			var mon = JS.getp(_t3, 1)
			_i2 += 1
			if ((JS.seq(slotText.to_lower(), mon.name.to_lower())) or (JS.seq(PSDexDataMod.toID(slotText), JS.getp(mon.species, "id")))):
				slot = i
				break
		if (slot < 0):
			return this_.emitChoiceError(("Can't switch: You do not have a Pokémon named \"" + slotText + "\" to switch to"))
	if (slot >= this_.pokemon.size()):
		return this_.emitChoiceError(("Can't switch: You do not have a Pokémon in slot " + JS.string((slot + 1)) + " to switch to"))
	elif (((slot < this_.active.size())) and (not (JS.truthy(JS.getp(JS.getp(this_.slotConditions, pokemon.position), "revivalblessing"))))):
		return this_.emitChoiceError("Can't switch: You can't switch to an active Pokémon")
	elif JS.getp(this_.choice, "switchIns").has(slot):
		return this_.emitChoiceError(("Can't switch: The Pokémon in slot " + JS.string((slot + 1)) + " can only switch in once"))
	var targetPokemon = JS.getp(this_.pokemon, slot)
	if JS.truthy(JS.getp(JS.getp(this_.slotConditions, pokemon.position), "revivalblessing")):
		if not (targetPokemon.fainted):
			return this_.emitChoiceError("Can't switch: You have to pass to a fainted Pokémon")
		JS.setp(this_.choice, "forcedSwitchesLeft", JS.call_fn(this_.battle.clampIntRange, this_.battle, [(JS.getp(this_.choice, "forcedSwitchesLeft") - 1), 0]))
		pokemon.switchFlag = false
		JS.getp(this_.choice, "actions").append({"choice": "revivalblessing", "pokemon": pokemon, "target": targetPokemon})
		return true
	if targetPokemon.fainted:
		return this_.emitChoiceError("Can't switch: You can't switch to a fainted Pokémon")
	if JS.truthy(JS.getp(JS.getp(this_.slotConditions, pokemon.position), "scapegoat")):
		JS.setp(this_.choice, "forcedSwitchesLeft", JS.call_fn(this_.battle.clampIntRange, this_.battle, [(JS.getp(this_.choice, "forcedSwitchesLeft") - 1), 0]))
		pokemon.switchFlag = false
		JS.getp(this_.choice, "actions").append({"choice": "scapegoat", "pokemon": pokemon, "target": targetPokemon})
		return true
	if (this_.requestState == "move"):
		if pokemon.trapped:
			var _f4 = func(req = null):
				var updated = false
				if JS.getp(req, "maybeTrapped"):
					JS.del(req, "maybeTrapped")
					updated = true
				if not (JS.getp(req, "trapped")):
					JS.setp(req, "trapped", true)
					updated = true
				return updated
			return this_.emitChoiceError("Can't switch: The active Pokémon is trapped", {"pokemon": pokemon, "update": _f4})
		elif pokemon.maybeTrapped:
			JS.setp(this_.choice, "cantUndo", ((JS.getp(this_.choice, "cantUndo")) or (pokemon.isLastActive())))
	elif (this_.requestState == "switch"):
		if not (JS.truthy(JS.getp(this_.choice, "forcedSwitchesLeft"))):
			JS.throw_error(JS.error("Player somehow switched too many Pokemon", "Error"))
			return null
		JS.setp(this_.choice, "forcedSwitchesLeft", JS.to_num(JS.getp(this_.choice, "forcedSwitchesLeft")) - 1)
	JS.getp(this_.choice, "switchIns").add(slot)
	JS.getp(this_.choice, "actions").append({"choice": (("instaswitch" if (this_.requestState == "switch") else "switch")), "pokemon": pokemon, "target": targetPokemon})
	return true

static func _queue_resolveAction_24(this_, action = null, midTurn = null):
	if not (JS.truthy(action)):
		JS.throw_error(JS.error("Action not passed to resolveAction", "Error"))
		return null
	if (JS.getp(action, "choice") == "pass"):
		return []
	var actions = [action]
	if ((not (JS.truthy(JS.getp(action, "side")))) and (JS.truthy(JS.getp(action, "pokemon")))):
		JS.setp(action, "side", JS.getp(JS.getp(action, "pokemon"), "side"))
	if ((not (JS.truthy(JS.getp(action, "move")))) and (JS.truthy(JS.getp(action, "moveid")))):
		JS.setp(action, "move", this_.battle.dex.getActiveMove(JS.getp(action, "moveid")))
	if not (JS.truthy(JS.getp(action, "order"))):
		var orders = {"team": 1, "start": 2, "instaswitch": 3, "beforeTurn": 4, "beforeTurnMove": 5, "revivalblessing": 6, "scapegoat": 7, "runUnnerve": 100, "runSwitch": 101, "switch": 103, "megaEvo": 104, "runDynamax": 105, "terastallize": 106, "priorityChargeMove": 107, "shift": 200, "residual": 300}
		if JS.has_key(orders, JS.getp(action, "choice")):
			JS.setp(action, "order", JS.getp(orders, JS.getp(action, "choice")))
		else:
			JS.setp(action, "order", 200)
			if not (JS.includes(["move", "event"], JS.getp(action, "choice"))):
				JS.throw_error(JS.error(("Unexpected orderless action " + JS.getp(action, "choice")), "Error"))
				return null
	if not (midTurn):
		if (JS.getp(action, "choice") == "move"):
			if ((((not (JS.truthy(JS.getp(action, "maxMove")))) and (not (JS.truthy(JS.getp(action, "zmove")))))) and (JS.truthy(JS.getp(JS.getp(action, "move"), "beforeTurnCallback")))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "beforeTurnMove", "pokemon": JS.getp(action, "pokemon"), "move": JS.getp(action, "move"), "targetLoc": JS.getp(action, "targetLoc")}))))
			if ((JS.truthy(JS.getp(action, "mega"))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "isSkyDropped", []))))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "megaEvo", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "terastallize"))) and (not (JS.truthy(JS.getp(JS.getp(action, "pokemon"), "terastallized"))))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "terastallize", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "maxMove"))) and (not (JS.truthy(JS.getp(JS.getp(JS.getp(action, "pokemon"), "volatiles"), "dynamax"))))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "runDynamax", "pokemon": JS.getp(action, "pokemon")}))))
			if ((((not (JS.truthy(JS.getp(action, "maxMove")))) and (not (JS.truthy(JS.getp(action, "zmove")))))) and (JS.truthy(JS.getp(JS.getp(action, "move"), "priorityChargeCallback")))):
				JS.unshift(actions, (JS.iter(this_.resolveAction({"choice": "priorityChargeMove", "pokemon": JS.getp(action, "pokemon"), "move": JS.getp(action, "move")}))))
			JS.setp(action, "fractionalPriority", this_.battle.runEvent("FractionalPriority", JS.getp(action, "pokemon"), JS.NULL, JS.getp(action, "move"), 0))
		elif JS.includes(["switch", "instaswitch"], JS.getp(action, "choice")):
			if (JS.type_of(JS.getp(JS.getp(action, "pokemon"), "switchFlag")) == "string"):
				JS.setp(action, "sourceEffect", this_.battle.dex.moves.get_(JS.getp(JS.getp(action, "pokemon"), "switchFlag")))
			JS.setp(JS.getp(action, "pokemon"), "switchFlag", false)
	var _t1 = JS.seq(this_.battle.gen, 7)
	var _t2 = (JS.getp(action, "mega") if (_t1) else _t1)
	var deferPriority = ((not JS.seq(JS.getp(action, "mega"), "done")) if JS.truthy(_t2) else _t2)
	if JS.truthy(JS.getp(action, "move")):
		var target = JS.NULL
		JS.setp(action, "move", this_.battle.dex.getActiveMove(JS.getp(action, "move")))
		if not (JS.truthy(JS.getp(action, "targetLoc"))):
			target = this_.battle.getRandomTarget(JS.getp(action, "pokemon"), JS.getp(action, "move"))
			if target:
				JS.setp(action, "targetLoc", JS.call_method(JS.getp(action, "pokemon"), "getLocOf", [target]))
		JS.setp(action, "originalTarget", JS.call_method(JS.getp(action, "pokemon"), "getAtLoc", [JS.getp(action, "targetLoc")]))
	if not (JS.truthy(deferPriority)):
		this_.battle.getActionSpeed(action)
	return actions

