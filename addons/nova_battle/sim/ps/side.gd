class_name PSSide
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/side.ts (Side).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var battle = null
var id = null
var n = null
var name = null
var avatar = null
var foe = null
var allySide = null
var team = null
var pokemon = null
var active = null
var pokemonLeft = null
var zMoveUsed = null
var dynamaxUsed = null
var faintedLastTurn = null
var faintedThisTurn = null
var totalFainted = null
var sideConditions = null
var slotConditions = null
var activeRequest = null
var choice = null
var lastMove = null
var lastEnemyMove = null
var lastSelectedMove = null
var lastSelectedMoveSlot = null
var lastEnemySelectedMove = null
const _CTOR_FIELDS_PSSide = {"activeRequest": true, "allySide": true, "avatar": true, "battle": true, "choice": true, "dynamaxUsed": true, "faintedLastTurn": true, "faintedThisTurn": true, "foe": true, "id": true, "lastEnemyMove": true, "lastEnemySelectedMove": true, "lastMove": true, "lastSelectedMove": true, "lastSelectedMoveSlot": true, "n": true, "name": true, "pokemon": true, "pokemonLeft": true, "sideConditions": true, "slotConditions": true, "team": true, "totalFainted": true, "zMoveUsed": true}
var requestState:
	get:
		return _js_get_requestState()
	set(value):
		pass

func _init(name_ = null, battle = null, sideNum = null, team = null) -> void:
	if PSObject._skip_init:
		return
	self.foe = JS.NULL
	self.allySide = JS.NULL
	self.lastSelectedMove = "nomove"
	self.lastSelectedMoveSlot = 0
	self.lastEnemySelectedMove = "nomove"
	var sideScripts = JS.getp(JS.getp(battle.dex.data, "Scripts"), "side")
	if JS.truthy(sideScripts):
		JS.assign(self, sideScripts)
	self.battle = battle
	if JS.truthy(JS.getp(self.battle.format, "side")):
		JS.assign(self, JS.getp(self.battle.format, "side"))
	self.id = JS.getp(["p1", "p2", "p3", "p4"], sideNum)
	self.n = sideNum
	self.name = name_
	self.avatar = ""
	self.team = team
	self.pokemon = []
	var _it1 = self.team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		self.addPokemon(set_)
	var _sw3 = self.battle.gameType
	if JS.seq(_sw3, "doubles"):
		self.active = [JS.NULL, JS.NULL]
	elif JS.seq(_sw3, "triples") or JS.seq(_sw3, "rotation"):
		self.active = [JS.NULL, JS.NULL, JS.NULL]
	else:
		self.active = [JS.NULL]
	self.pokemonLeft = self.pokemon.size()
	self.faintedLastTurn = JS.NULL
	self.faintedThisTurn = JS.NULL
	self.totalFainted = 0
	self.zMoveUsed = false
	self.dynamaxUsed = (not JS.seq(self.battle.gen, 8))
	self.sideConditions = {}
	self.slotConditions = []
	var i = 0
	while (i < self.active.size()):
		JS.setp(self.slotConditions, i, {})
		i = i + 1
	self.activeRequest = JS.NULL
	self.choice = {"cantUndo": false, "error": "", "actions": [], "forcedSwitchesLeft": 0, "forcedPassesLeft": 0, "switchIns": JSSet.new(), "zMove": false, "mega": false, "ultra": false, "dynamax": false, "terastallize": false}
	self.lastMove = JS.NULL
	self.lastEnemyMove = JS.NULL

func _js_get_requestState():
	if ((JS.is_null(self.activeRequest)) or (JS.getp(self.activeRequest, "wait"))):
		return ""
	if JS.getp(self.activeRequest, "teamPreview"):
		return "teampreview"
	if JS.truthy(JS.getp(self.activeRequest, "forceSwitch")):
		return "switch"
	return "move"

func toJSON():
	if _dyn.has("toJSON"):
		return JS.call_fn(_dyn["toJSON"], self, [])
	return PSStateMod.State.serializeSide(self)

func addPokemon(set_ = null):
	if _dyn.has("addPokemon"):
		return JS.call_fn(_dyn["addPokemon"], self, [set_])
	if (self.pokemon.size() >= 24):
		return JS.NULL
	var newPokemon = PSPokemon.new(set_, self)
	newPokemon.position = self.pokemon.size()
	self.pokemon.append(newPokemon)
	self.pokemonLeft = JS.to_num(self.pokemonLeft) + 1
	return newPokemon

func canDynamaxNow():
	if _dyn.has("canDynamaxNow"):
		return JS.call_fn(_dyn["canDynamaxNow"], self, [])
	if (not JS.seq(self.battle.gen, 8)):
		return false
	if (((self.battle.gameType == "multi")) and ((not JS.seq(JS.mod(self.battle.turn, 2), JS.getp([1, 1, 0, 0], self.n))))):
		return false
	return (not self.dynamaxUsed)

func getChoice():
	if _dyn.has("getChoice"):
		return JS.call_fn(_dyn["getChoice"], self, [])
	var _f1 = func(action = null):
		return (JS.getp(action, "choice") == "team")
	if (((JS.getp(self.choice, "actions").size() > 1)) and (JS.every(JS.getp(self.choice, "actions"), _f1))):
		var _f2 = func(action_2 = null):
			return (JS.getp(action_2, "pokemon").position + 1)
		return ("team " + JS.join(JS.map(JS.getp(self.choice, "actions"), _f2), ", "))
	var _f4 = func(action_3 = null):
		var _sw3 = JS.getp(action_3, "choice")
		if JS.seq(_sw3, "move"):
			if JS.getp(action_3, "originalChoice"):
				return JS.getp(action_3, "originalChoice")
			var details = ""
			if ((JS.truthy(JS.getp(action_3, "targetLoc"))) and ((JS.to_num(self.battle.activePerHalf) > 1))):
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
		elif JS.seq(_sw3, "switch") or JS.seq(_sw3, "instaswitch") or JS.seq(_sw3, "revivalblessing"):
			return ("switch " + JS.string((JS.getp(action_3, "target").position + 1)))
		elif JS.seq(_sw3, "team"):
			return ("team " + JS.string((JS.getp(action_3, "pokemon").position + 1)))
		else:
			return JS.getp(action_3, "choice")
	return JS.join(JS.map(JS.getp(self.choice, "actions"), _f4), ", ")

func toString():
	if _dyn.has("toString"):
		return JS.call_fn(_dyn["toString"], self, [])
	return (self.id + ": " + self.name)

func getRequestData(forAlly = null):
	if _dyn.has("getRequestData"):
		return JS.call_fn(_dyn["getRequestData"], self, [forAlly])
	var data = {"name": self.name, "id": self.id, "pokemon": []}
	var _it1 = self.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.getp(data, "pokemon").append(pokemon.getSwitchRequestData(forAlly))
	return data

func randomFoe():
	if _dyn.has("randomFoe"):
		return JS.call_fn(_dyn["randomFoe"], self, [])
	var actives = self.foes()
	if not (JS.truthy(actives.size())):
		return JS.NULL
	return self.battle.sample(actives)

func foeSidesWithConditions():
	if _dyn.has("foeSidesWithConditions"):
		return JS.call_fn(_dyn["foeSidesWithConditions"], self, [])
	if (self.battle.gameType == "freeforall"):
		var _f1 = func(side = null):
			return (not JS.seq(side, self))
		return JS.filter(self.battle.sides, _f1)
	return [self.foe]

func foePokemonLeft():
	if _dyn.has("foePokemonLeft"):
		return JS.call_fn(_dyn["foePokemonLeft"], self, [])
	if (self.battle.gameType == "freeforall"):
		var _f1 = func(side = null):
			return (not JS.seq(side, self))
		var _f2 = func(side_2 = null):
			return side_2.pokemonLeft
		var _f3 = func(a = null, b = null):
			return (a + b)
		return JS.reduce(JS.map(JS.filter(self.battle.sides, _f1), _f2), _f3)
	if self.foe.allySide:
		return (self.foe.pokemonLeft + self.foe.allySide.pokemonLeft)
	return self.foe.pokemonLeft

func allies(all = null):
	if _dyn.has("allies"):
		return JS.call_fn(_dyn["allies"], self, [all])
	var _f1 = func(ally = null):
		return ally
	var allies = JS.filter(self.activeTeam(), _f1)
	if not (all):
		var _f2 = func(ally_2 = null):
			return (not not (JS.truthy(ally_2.hp)))
		allies = JS.filter(allies, _f2)
	return allies

func foes(all = null):
	if _dyn.has("foes"):
		return JS.call_fn(_dyn["foes"], self, [all])
	if (self.battle.gameType == "freeforall"):
		var _f1 = func(side = null):
			return JS.getp(side.active, 0)
		var _f2 = func(pokemon = null):
			return ((((pokemon) and ((not JS.seq(pokemon.side, self))))) and (((all) or (not (not (JS.truthy(pokemon.hp)))))))
		return JS.filter(JS.map(self.battle.sides, _f1), _f2)
	return self.foe.allies(all)

func activeTeam():
	if _dyn.has("activeTeam"):
		return JS.call_fn(_dyn["activeTeam"], self, [])
	if (not (self.battle.gameType == "multi")):
		return self.active
	return JS.concat(JS.getp(self.battle.sides, JS.mod(self.n, 2)).active, [JS.getp(self.battle.sides, (JS.mod(self.n, 2) + 2)).active])

func hasAlly(pokemon = null):
	if _dyn.has("hasAlly"):
		return JS.call_fn(_dyn["hasAlly"], self, [pokemon])
	return ((JS.seq(pokemon.side, self)) or (JS.seq(pokemon.side, self.allySide)))

func addSideCondition(status = null, source = null, sourceEffect = null):
	if _dyn.has("addSideCondition"):
		return JS.call_fn(_dyn["addSideCondition"], self, [status, source, sourceEffect])
	if source == null:
		source = JS.NULL
	if sourceEffect == null:
		sourceEffect = JS.NULL
	if ((not (source)) and (JS.truthy((null if JS.nullish(self.battle.event) else JS.getp(self.battle.event, "target"))))):
		source = JS.getp(self.battle.event, "target")
	if JS.seq(source, "debug"):
		source = JS.getp(self.active, 0)
	if not (source):
		JS.throw_error(JS.error("setting sidecond without a source", "Error"))
		return null
	if not (JS.truthy(Callable(source, "getSlot"))):
		source = JS.getp(JS.getp((source), "active"), 0)
	status = self.battle.dex.conditions.get_(status)
	if JS.truthy(JS.getp(self.sideConditions, JS.getp(status, "id"))):
		if not (JS.truthy(JS.getp((status), "onSideRestart"))):
			return false
		return self.battle.singleEvent("SideRestart", status, JS.getp(self.sideConditions, JS.getp(status, "id")), self, source, sourceEffect)
	JS.setp(self.sideConditions, JS.getp(status, "id"), self.battle.initEffectState({"id": JS.getp(status, "id"), "target": self, "source": source, "sourceSlot": source.getSlot(), "duration": JS.getp(status, "duration")}))
	if JS.truthy(JS.getp(status, "durationCallback")):
		JS.setp(JS.getp(self.sideConditions, JS.getp(status, "id")), "duration", JS.call_fn(JS.getp(status, "durationCallback"), self.battle, [JS.getp(self.active, 0), source, sourceEffect]))
	if not (JS.truthy(self.battle.singleEvent("SideStart", status, JS.getp(self.sideConditions, JS.getp(status, "id")), self, source, sourceEffect))):
		JS.del(self.sideConditions, JS.getp(status, "id"))
		return false
	self.battle.runEvent("SideConditionStart", self, source, status)
	return true

func getSideCondition(status = null):
	if _dyn.has("getSideCondition"):
		return JS.call_fn(_dyn["getSideCondition"], self, [status])
	status = self.battle.dex.conditions.get_(status)
	if not (JS.truthy(JS.getp(self.sideConditions, JS.getp(status, "id")))):
		return JS.NULL
	return status

func getSideConditionData(status = null):
	if _dyn.has("getSideConditionData"):
		return JS.call_fn(_dyn["getSideConditionData"], self, [status])
	status = self.battle.dex.conditions.get_(status)
	return (JS.getp(self.sideConditions, JS.getp(status, "id")) if JS.truthy(JS.getp(self.sideConditions, JS.getp(status, "id"))) else JS.NULL)

func removeSideCondition(status = null):
	if _dyn.has("removeSideCondition"):
		return JS.call_fn(_dyn["removeSideCondition"], self, [status])
	status = self.battle.dex.conditions.get_(status)
	if not (JS.truthy(JS.getp(self.sideConditions, JS.getp(status, "id")))):
		return false
	self.battle.singleEvent("SideEnd", status, JS.getp(self.sideConditions, JS.getp(status, "id")), self)
	JS.del(self.sideConditions, JS.getp(status, "id"))
	return true

func addSlotCondition(target = null, status = null, source = null, sourceEffect = null):
	if _dyn.has("addSlotCondition"):
		return JS.call_fn(_dyn["addSlotCondition"], self, [target, status, source, sourceEffect])
	if source == null:
		source = JS.NULL
	if sourceEffect == null:
		sourceEffect = JS.NULL
	if JS.nullish(source):
		source = ((null if JS.nullish(self.battle.event) else JS.getp(self.battle.event, "target")) if JS.truthy((null if JS.nullish(self.battle.event) else JS.getp(self.battle.event, "target"))) else JS.NULL)
	if JS.seq(source, "debug"):
		source = JS.getp(self.active, 0)
	if (target is PSPokemon):
		target = target.position
	if not (source):
		JS.throw_error(JS.error("setting sidecond without a source", "Error"))
		return null
	status = self.battle.dex.conditions.get_(status)
	if JS.truthy(JS.getp(JS.getp(self.slotConditions, target), JS.getp(status, "id"))):
		if not (JS.truthy(JS.getp(status, "onRestart"))):
			return false
		return self.battle.singleEvent("Restart", status, JS.getp(JS.getp(self.slotConditions, target), JS.getp(status, "id")), self, source, sourceEffect)
	JS.setp(JS.getp(self.slotConditions, target), JS.getp(status, "id"), self.battle.initEffectState({"id": JS.getp(status, "id"), "target": self, "source": source, "sourceSlot": source.getSlot(), "isSlotCondition": true, "duration": JS.getp(status, "duration")}))
	var conditionState = JS.getp(JS.getp(self.slotConditions, target), JS.getp(status, "id"))
	if JS.truthy(JS.getp(status, "durationCallback")):
		JS.setp(conditionState, "duration", JS.call_fn(JS.getp(status, "durationCallback"), self.battle, [JS.getp(self.active, 0), source, sourceEffect]))
	if not (JS.truthy(self.battle.singleEvent("Start", status, conditionState, JS.getp(self.active, target), source, sourceEffect))):
		JS.del(JS.getp(self.slotConditions, target), JS.getp(status, "id"))
		return false
	return true

func getSlotCondition(target = null, status = null):
	if _dyn.has("getSlotCondition"):
		return JS.call_fn(_dyn["getSlotCondition"], self, [target, status])
	if (target is PSPokemon):
		target = target.position
	status = self.battle.dex.conditions.get_(status)
	if not (JS.truthy(JS.getp(JS.getp(self.slotConditions, target), JS.getp(status, "id")))):
		return JS.NULL
	return status

func removeSlotCondition(target = null, status = null):
	if _dyn.has("removeSlotCondition"):
		return JS.call_fn(_dyn["removeSlotCondition"], self, [target, status])
	if (target is PSPokemon):
		target = target.position
	status = self.battle.dex.conditions.get_(status)
	if not (JS.truthy(JS.getp(JS.getp(self.slotConditions, target), JS.getp(status, "id")))):
		return false
	self.battle.singleEvent("End", status, JS.getp(JS.getp(self.slotConditions, target), JS.getp(status, "id")), JS.getp(self.active, target))
	JS.del(JS.getp(self.slotConditions, target), JS.getp(status, "id"))
	return true

func send(...parts):
	if _dyn.has("send"):
		return JS.call_fn(_dyn["send"], self, [] + parts)
	var _f1 = func(part = null):
		if (not (JS.type_of(part) == "function")):
			return part
		return JS.invoke(part, [self])
	var sideUpdate = ("|" + JS.join(JS.map(parts, _f1), "|"))
	JS.call_fn(self.battle.send, self.battle, ["sideupdate", (self.id + "\n" + sideUpdate)])

func emitRequest(update = null, updatedRequest = null):
	if _dyn.has("emitRequest"):
		return JS.call_fn(_dyn["emitRequest"], self, [update, updatedRequest])
	if update == null:
		update = self.activeRequest
	if updatedRequest == null:
		updatedRequest = false
	if updatedRequest:
		JS.setp((self.activeRequest), "update", true)
	JS.call_fn(self.battle.send, self.battle, ["sideupdate", (self.id + "\n|request|" + JS.json_stringify(update))])
	self.activeRequest = update

func emitChoiceError(message = null, update = null):
	if _dyn.has("emitChoiceError"):
		return JS.call_fn(_dyn["emitChoiceError"], self, [message, update])
	JS.setp(self.choice, "error", message)
	var updated = (self.updateRequestForPokemon(JS.getp(update, "pokemon"), JS.getp(update, "update")) if JS.truthy(update) else JS.NULL)
	var type = ("[" + ("Unavailable" if updated else "Invalid") + " choice]")
	JS.call_fn(self.battle.send, self.battle, ["sideupdate", (self.id + "\n|error|" + type + " " + message)])
	if updated:
		self.emitRequest(self.activeRequest, true)
	if self.battle.strictChoices:
		JS.throw_error(JS.error((type + " " + message), "Error"))
		return null
	return false

func isChoiceDone():
	if _dyn.has("isChoiceDone"):
		return JS.call_fn(_dyn["isChoiceDone"], self, [])
	if not (self.requestState):
		return true
	if JS.truthy(JS.getp(self.choice, "forcedSwitchesLeft")):
		return false
	if (self.requestState == "teampreview"):
		return (JS.getp(self.choice, "actions").size() >= self.pickedTeamSize())
	self.getChoiceIndex()
	return (JS.getp(self.choice, "actions").size() >= self.active.size())

func chooseMove(moveText = null, targetLoc = null, event = null):
	if _dyn.has("chooseMove"):
		return JS.call_fn(_dyn["chooseMove"], self, [moveText, targetLoc, event])
	if targetLoc == null:
		targetLoc = 0
	if event == null:
		event = ""
	if (not (self.requestState == "move")):
		return self.emitChoiceError(("Can't move: You need a " + self.requestState + " response"))
	var index = self.getChoiceIndex()
	if (index >= self.active.size()):
		return self.emitChoiceError("Can't move: You sent more choices than unfainted Pokémon.")
	var autoChoose = (not JS.truthy(moveText))
	var pokemon = JS.getp(self.active, index)
	var request = pokemon.getMoveRequestData()
	var moveSlot = null
	var moveid = [""]
	var targetType = ""
	if autoChoose:
		moveText = 1
	if (((JS.type_of(moveText) == "number")) or (((moveText) and (JS.regex("^[0-9]+$", "").test(moveText))))):
		var moveIndex = (JS.to_num(moveText) - 1)
		if (((((moveIndex < 0)) or ((moveIndex >= JS.getp(request, "moves").size())))) or (not (JS.truthy(JS.getp(JS.getp(request, "moves"), moveIndex))))):
			return self.emitChoiceError(("Can't move: Your " + pokemon.name + " doesn't have a move " + JS.string((moveIndex + 1))))
		moveSlot = moveIndex
		moveid[0] = JS.getp(JS.getp(JS.getp(request, "moves"), moveIndex), "id")
		targetType = JS.getp(JS.getp(JS.getp(request, "moves"), moveIndex), "target")
	else:
		moveid[0] = JS.invoke(PSDexMod.toID, [moveText])
		if moveid[0].begins_with("hiddenpower"):
			moveid[0] = "hiddenpower"
		var _it1 = JS.iter(JS.entries_of(JS.getp(request, "moves")))
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var i = JS.getp(_t3, 0)
			var move = JS.getp(_t3, 1)
			_i2 += 1
			if (not JS.seq(JS.getp(move, "id"), moveid[0])):
				continue
			moveSlot = i
			targetType = (JS.getp(move, "target") if (JS.getp(move, "target")) else "normal")
			break
		if ((((not (targetType)) and (JS.includes(["", "dynamax"], event)))) and (JS.truthy(JS.getp(request, "maxMoves")))):
			var _it4 = JS.iter(JS.entries_of(JS.getp(JS.getp(request, "maxMoves"), "maxMoves")))
			var _i5 = 0
			while _i5 < _it4.size():
				var _t6 = _it4[_i5]
				var i_2 = JS.getp(_t6, 0)
				var moveRequest = JS.getp(_t6, 1)
				_i5 += 1
				if JS.seq(moveid[0], JS.getp(moveRequest, "move")):
					moveid[0] = JS.getp(JS.getp(JS.getp(request, "moves"), i_2), "id")
					moveSlot = i_2
					targetType = JS.getp(moveRequest, "target")
					event = "dynamax"
					break
		if ((((not (targetType)) and (JS.includes(["", "zmove"], event)))) and (JS.truthy(JS.getp(request, "canZMove")))):
			var _it7 = JS.iter(JS.call_method(JS.getp(request, "canZMove"), "entries", []))
			var _i8 = 0
			while _i8 < _it7.size():
				var _t9 = _it7[_i8]
				var i_3 = JS.getp(_t9, 0)
				var moveRequest_2 = JS.getp(_t9, 1)
				_i8 += 1
				if not (JS.truthy(moveRequest_2)):
					continue
				if JS.seq(moveid[0], JS.invoke(PSDexMod.toID, [JS.getp(moveRequest_2, "move")])):
					moveid[0] = JS.getp(JS.getp(JS.getp(request, "moves"), i_3), "id")
					moveSlot = i_3
					targetType = JS.getp(moveRequest_2, "target")
					event = "zmove"
					break
		if not (targetType):
			if (not (moveid[0] == "testfight")):
				return self.emitChoiceError(("Can't move: Your " + pokemon.name + " doesn't have a move matching " + moveid[0]))
	var moves = pokemon.getMoves()
	if autoChoose:
		var _it10 = JS.iter(JS.entries_of(JS.getp(request, "moves")))
		var _i11 = 0
		while _i11 < _it10.size():
			var _t12 = _it10[_i11]
			var i_4 = JS.getp(_t12, 0)
			var move_2 = JS.getp(_t12, 1)
			_i11 += 1
			if JS.getp(move_2, "disabled"):
				continue
			if (((((i_4 < moves.size())) and (JS.seq(JS.getp(move_2, "id"), JS.getp(JS.getp(moves, i_4), "id"))))) and (JS.getp(JS.getp(moves, i_4), "disabled"))):
				continue
			moveid[0] = JS.getp(move_2, "id")
			moveSlot = i_4
			targetType = JS.getp(move_2, "target")
			break
	var move_3 = self.battle.dex.moves.get_(moveid[0])
	var zMove = (self.battle.actions.getZMove(move_3, pokemon) if (event == "zmove") else null)
	if (((event == "zmove")) and (not (zMove))):
		return self.emitChoiceError(("Can't move: " + pokemon.name + " can't use " + JS.getp(move_3, "name") + " as a Z-move"))
	if ((zMove) and (JS.getp(self.choice, "zMove"))):
		return self.emitChoiceError("Can't move: You can't Z-move more than once per battle")
	if zMove:
		targetType = JS.getp(self.battle.dex.moves.get_(zMove), "target")
	var maxMove = (self.battle.actions.getMaxMove(move_3, pokemon) if (((event == "dynamax")) or (JS.truthy(JS.getp(pokemon.volatiles, "dynamax")))) else null)
	if (((event == "dynamax")) and (not (JS.truthy(maxMove)))):
		return self.emitChoiceError(("Can't move: " + pokemon.name + " can't use " + JS.getp(move_3, "name") + " as a Max Move"))
	if JS.truthy(maxMove):
		targetType = JS.getp(self.battle.dex.moves.get_(maxMove), "target")
	if ((autoChoose) or ((moveid[0] == "testfight"))):
		targetLoc = 0
	elif self.battle.actions.targetTypeChoices(targetType):
		if ((not (JS.truthy(targetLoc))) and ((self.active.size() >= 2))):
			return self.emitChoiceError(("Can't move: " + JS.getp(move_3, "name") + " needs a target"))
		if not (self.battle.validTargetLoc(targetLoc, pokemon, targetType)):
			return self.emitChoiceError(("Can't move: Invalid target for " + JS.getp(move_3, "name")))
	else:
		if JS.truthy(targetLoc):
			return self.emitChoiceError(("Can't move: You can't choose a target for " + JS.getp(move_3, "name")))
	var originalChoice = ("move " + moveid[0])
	if ((JS.truthy(targetLoc)) and ((JS.to_num(self.battle.activePerHalf) > 1))):
		originalChoice = originalChoice + (" " + ("+" if (targetLoc > 0) else "") + JS.string(targetLoc))
	if event:
		originalChoice = originalChoice + (" " + event)
	var _t13 = pokemon.getLockedMove()
	var lockedMove = (_t13 if JS.truthy(_t13) else pokemon.getSemiLockedMove())
	if JS.truthy(lockedMove):
		var lockedMoveTargetLoc = (pokemon.lastMoveTargetLoc if JS.truthy(pokemon.lastMoveTargetLoc) else 0)
		var lockedMoveID = JS.invoke(PSDexMod.toID, [lockedMove])
		if JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, lockedMoveID)) else JS.getp(JS.getp(pokemon.volatiles, lockedMoveID), "targetLoc"))):
			lockedMoveTargetLoc = JS.getp(JS.getp(pokemon.volatiles, lockedMoveID), "targetLoc")
		if pokemon.maybeLocked:
			JS.setp(self.choice, "cantUndo", true)
		JS.getp(self.choice, "actions").append({"choice": "move", "pokemon": pokemon, "targetLoc": lockedMoveTargetLoc, "moveid": lockedMoveID, "originalChoice": originalChoice})
		return true
	elif ((JS.seq(self.battle.gen, 1)) and (((JS.includes(["frz", "slp"], pokemon.status)) or (JS.truthy(JS.getp(pokemon.volatiles, "partiallytrapped")))))):
		if pokemon.maybeLocked:
			JS.setp(self.choice, "cantUndo", true)
		JS.getp(self.choice, "actions").append({"choice": "move", "pokemon": pokemon, "moveid": "fight", "originalChoice": originalChoice})
		return true
	elif not (JS.truthy(moves.size())):
		if (JS.to_num(self.battle.gen) <= 4):
			self.send("-activate", pokemon, "move: Struggle")
		if pokemon.maybeLocked:
			JS.setp(self.choice, "cantUndo", true)
		JS.getp(self.choice, "actions").append({"choice": "move", "pokemon": pokemon, "moveid": "struggle", "originalChoice": originalChoice})
		return true
	elif (moveid[0] == "testfight"):
		if not (pokemon.maybeLocked):
			return self.emitChoiceError(("Can't move: " + pokemon.name + "'s Fight button is known to be safe"))
		var _f14 = func(req = null):
			return self.updateDisabledRequest(pokemon, req)
		self.updateRequestForPokemon(pokemon, _f14)
		self.emitRequest(self.activeRequest, true)
		JS.setp(self.choice, "error", "Hack to avoid sending error messages to the client :D")
		return false
	elif JS.truthy(maxMove):
		if pokemon.maxMoveDisabled(move_3):
			return self.emitChoiceError(("Can't move: " + pokemon.name + "'s " + JS.getp(maxMove, "name") + " is disabled"))
	elif JS.seq(self.battle.gen, 1):
		if JS.getp(JS.getp(moves, moveSlot), "disabled"):
			return self.emitChoiceError(("Can't move: " + pokemon.name + "'s " + JS.getp(move_3, "name") + " is disabled"))
	elif not (zMove):
		var isEnabled = false
		var disabledSource = [""]
		var _it15 = moves
		var _i16 = 0
		while _i16 < _it15.size():
			var m = _it15[_i16]
			_i16 += 1
			if (not JS.seq(JS.getp(m, "id"), moveid[0])):
				continue
			if not (JS.getp(m, "disabled")):
				isEnabled = true
				break
			elif JS.getp(m, "disabledSource"):
				disabledSource[0] = JS.getp(m, "disabledSource")
		if not (isEnabled):
			if autoChoose:
				JS.throw_error(JS.error("autoChoose chose a disabled move", "Error"))
				return null
			var _t20 = ("Can't move: " + pokemon.name + "'s " + JS.getp(move_3, "name") + " is disabled")
			var _f19 = func(req_2 = null):
				var updated = self.updateDisabledRequest(pokemon, req_2)
				var _it17 = JS.getp(req_2, "moves")
				var _i18 = 0
				while _i18 < _it17.size():
					var m_2 = _it17[_i18]
					_i18 += 1
					if JS.seq(JS.getp(m_2, "id"), moveid[0]):
						if not (JS.getp(m_2, "disabled")):
							JS.setp(m_2, "disabled", true)
							updated = true
						if (not JS.seq(JS.getp(m_2, "disabledSource"), disabledSource[0])):
							JS.setp(m_2, "disabledSource", disabledSource[0])
							updated = true
						break
				return updated
			return self.emitChoiceError(_t20, {"pokemon": pokemon, "update": _f19})
	var mixandmega = (JS.getp(self.battle.format, "mod") == "mixandmega")
	var mega = ((event == "mega"))
	var megax = ((event == "megax"))
	var megay = ((event == "megay"))
	if ((mega) and (not (pokemon.canMegaEvo))):
		return self.emitChoiceError(("Can't move: " + pokemon.name + " can't mega evolve"))
	if ((megax) and (not (pokemon.canMegaEvoX))):
		return self.emitChoiceError(("Can't move: " + pokemon.name + " can't mega evolve X"))
	if ((megay) and (not (pokemon.canMegaEvoY))):
		return self.emitChoiceError(("Can't move: " + pokemon.name + " can't mega evolve Y"))
	if ((((((((mega) or (megax))) or (megay))) and (JS.getp(self.choice, "mega")))) and (not (mixandmega))):
		return self.emitChoiceError("Can't move: You can only mega-evolve once per battle")
	var ultra = ((event == "ultra"))
	if ((ultra) and (not (pokemon.canUltraBurst))):
		return self.emitChoiceError(("Can't move: " + pokemon.name + " can't ultra burst"))
	if ((((ultra) and (JS.getp(self.choice, "ultra")))) and (not (mixandmega))):
		return self.emitChoiceError("Can't move: You can only ultra burst once per battle")
	var dynamax = ((event == "dynamax"))
	var canDynamax = (null if JS.nullish((self.activeRequest)) else JS.getp(JS.getp(JS.getp((self.activeRequest), "active"), JS.index_of(self.active, pokemon)), "canDynamax"))
	if ((dynamax) and (((JS.getp(self.choice, "dynamax")) or (not (canDynamax))))):
		if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
			dynamax = false
		else:
			if (not JS.seq(self.battle.gen, 8)):
				return self.emitChoiceError("Can't move: Dynamaxing doesn't outside of Gen 8.")
			elif pokemon.side.canDynamaxNow():
				return self.emitChoiceError(("Can't move: " + pokemon.name + " can't Dynamax now."))
			elif (null if JS.nullish(pokemon.side.allySide) else pokemon.side.allySide.canDynamaxNow()):
				return self.emitChoiceError("Can't move: It's your partner's turn to Dynamax.")
			return self.emitChoiceError("Can't move: You can only Dynamax once per battle.")
	var terastallize = ((event == "terastallize"))
	if ((terastallize) and (not (pokemon.canTerastallize))):
		return self.emitChoiceError(("Can't move: " + pokemon.name + " can't Terastallize."))
	if ((terastallize) and (JS.getp(self.choice, "terastallize"))):
		return self.emitChoiceError("Can't move: You can only Terastallize once per battle.")
	if ((terastallize) and ((not JS.seq(self.battle.gen, 9)))):
		return self.emitChoiceError("Can't move: You can only Terastallize in Gen 9.")
	if (moveSlot == null):
		JS.throw_error(JS.error("moveSlot should have been set by this point", "Error"))
		return null
	JS.getp(self.choice, "actions").append({"choice": "move", "pokemon": pokemon, "targetLoc": targetLoc, "moveid": moveid[0], "moveSlot": moveSlot, "mega": ((mega) or (ultra)), "megax": megax, "megay": megay, "zmove": zMove, "maxMove": (JS.getp(maxMove, "id") if JS.truthy(maxMove) else null), "terastallize": (pokemon.teraType if terastallize else null)})
	if ((pokemon.maybeDisabled) and ((((self.battle.gameType == "singles")) or ((((JS.to_num(self.battle.gen) <= 3)) and (not (self.battle.actions.targetTypeChoices(targetType)))))))):
		JS.setp(self.choice, "cantUndo", true)
	if ((((mega) or (megax))) or (megay)):
		JS.setp(self.choice, "mega", true)
	if ultra:
		JS.setp(self.choice, "ultra", true)
	if zMove:
		JS.setp(self.choice, "zMove", true)
	if dynamax:
		JS.setp(self.choice, "dynamax", true)
	if terastallize:
		JS.setp(self.choice, "terastallize", true)
	return true

func updateDisabledRequest(pokemon = null, req = null):
	if _dyn.has("updateDisabledRequest"):
		return JS.call_fn(_dyn["updateDisabledRequest"], self, [pokemon, req])
	var updated = false
	if pokemon.maybeLocked:
		pokemon.maybeLocked = false
		JS.del(req, "maybeLocked")
		updated = true
	if ((pokemon.maybeDisabled) and ((not (self.battle.gameType == "singles")))):
		if (JS.to_num(self.battle.gen) >= 4):
			pokemon.maybeDisabled = false
			JS.del(req, "maybeDisabled")
			updated = true
		var _it1 = JS.getp(req, "moves")
		var _i2 = 0
		while _i2 < _it1.size():
			var m = _it1[_i2]
			_i2 += 1
			var _t3 = pokemon.getMoveData(JS.getp(m, "id"))
			var disabled = (null if JS.nullish(_t3) else JS.getp(_t3, "disabled"))
			if ((disabled) and ((((JS.to_num(self.battle.gen) >= 4)) or (self.battle.actions.targetTypeChoices(JS.getp(m, "target")))))):
				JS.setp(m, "disabled", true)
				updated = true
	var _f4 = func(m_2 = null):
		return (JS.getp(m_2, "disabled") if (JS.getp(m_2, "disabled")) else JS.seq(JS.getp(m_2, "id"), "struggle"))
	if JS.every(JS.getp(req, "moves"), _f4):
		if JS.getp(req, "canMegaEvo"):
			JS.setp(req, "canMegaEvo", false)
			updated = true
		if JS.getp(req, "canMegaEvoX"):
			JS.setp(req, "canMegaEvoX", false)
			updated = true
		if JS.getp(req, "canMegaEvoY"):
			JS.setp(req, "canMegaEvoY", false)
			updated = true
		if JS.getp(req, "canUltraBurst"):
			JS.setp(req, "canUltraBurst", false)
			updated = true
		if JS.truthy(JS.getp(req, "canZMove")):
			JS.setp(req, "canZMove", null)
			updated = true
		if JS.getp(req, "canDynamax"):
			JS.setp(req, "canDynamax", false)
			JS.del(req, "maxMoves")
			updated = true
		if JS.getp(req, "canTerastallize"):
			JS.setp(req, "canTerastallize", null)
			updated = true
	return updated

func updateRequestForPokemon(pokemon = null, update = null):
	if _dyn.has("updateRequestForPokemon"):
		return JS.call_fn(_dyn["updateRequestForPokemon"], self, [pokemon, update])
	if not (JS.truthy((null if JS.nullish((self.activeRequest)) else JS.getp((self.activeRequest), "active")))):
		JS.throw_error(JS.error("Can't update a request without active Pokemon", "Error"))
		return null
	var req = JS.getp(JS.getp((self.activeRequest), "active"), pokemon.position)
	if not (JS.truthy(req)):
		JS.throw_error(JS.error("Pokemon not found in request's active field", "Error"))
		return null
	var _t1 = JS.invoke(update, [req])
	return (true if JS.nullish(_t1) else _t1)

func chooseSwitch(slotText = null):
	if _dyn.has("chooseSwitch"):
		return JS.call_fn(_dyn["chooseSwitch"], self, [slotText])
	if (((not (self.requestState == "move"))) and ((not (self.requestState == "switch")))):
		return self.emitChoiceError(("Can't switch: You need a " + self.requestState + " response"))
	var index = self.getChoiceIndex()
	if (index >= self.active.size()):
		if (self.requestState == "switch"):
			return self.emitChoiceError("Can't switch: You sent more switches than Pokémon that need to switch")
		return self.emitChoiceError("Can't switch: You sent more choices than unfainted Pokémon")
	var pokemon = JS.getp(self.active, index)
	var slot = null
	if not (slotText):
		if (not (self.requestState == "switch")):
			return self.emitChoiceError("Can't switch: You need to select a Pokémon to switch in")
		if JS.truthy(JS.getp(JS.getp(self.slotConditions, pokemon.position), "revivalblessing")):
			slot = 0
			while not (JS.getp(self.pokemon, slot).fainted):
				slot = slot + 1
		else:
			if not (JS.truthy(JS.getp(self.choice, "forcedSwitchesLeft"))):
				return self.choosePass()
			slot = self.active.size()
			while ((JS.getp(self.choice, "switchIns").has(slot)) or (JS.getp(self.pokemon, slot).fainted)):
				slot = slot + 1
	else:
		slot = (JS.parse_int(slotText) - 1)
	if ((JS.is_nan_(slot)) or ((slot < 0))):
		slot = -1
		var _it1 = JS.iter(JS.entries_of(self.pokemon))
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var i = JS.getp(_t3, 0)
			var mon = JS.getp(_t3, 1)
			_i2 += 1
			if ((JS.seq(slotText.to_lower(), mon.name.to_lower())) or (JS.seq(JS.invoke(PSDexMod.toID, [slotText]), JS.getp(mon.species, "id")))):
				slot = i
				break
		if (slot < 0):
			return self.emitChoiceError(("Can't switch: You do not have a Pokémon named \"" + slotText + "\" to switch to"))
	if (slot >= self.pokemon.size()):
		return self.emitChoiceError(("Can't switch: You do not have a Pokémon in slot " + JS.string((slot + 1)) + " to switch to"))
	elif (((slot < self.active.size())) and (not (JS.truthy(JS.getp(JS.getp(self.slotConditions, pokemon.position), "revivalblessing"))))):
		return self.emitChoiceError("Can't switch: You can't switch to an active Pokémon")
	elif JS.getp(self.choice, "switchIns").has(slot):
		return self.emitChoiceError(("Can't switch: The Pokémon in slot " + JS.string((slot + 1)) + " can only switch in once"))
	var targetPokemon = JS.getp(self.pokemon, slot)
	if JS.truthy(JS.getp(JS.getp(self.slotConditions, pokemon.position), "revivalblessing")):
		if not (targetPokemon.fainted):
			return self.emitChoiceError("Can't switch: You have to pass to a fainted Pokémon")
		JS.setp(self.choice, "forcedSwitchesLeft", JS.call_fn(self.battle.clampIntRange, self.battle, [(JS.getp(self.choice, "forcedSwitchesLeft") - 1), 0]))
		pokemon.switchFlag = false
		JS.getp(self.choice, "actions").append({"choice": "revivalblessing", "pokemon": pokemon, "target": targetPokemon})
		return true
	if targetPokemon.fainted:
		return self.emitChoiceError("Can't switch: You can't switch to a fainted Pokémon")
	if (self.requestState == "move"):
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
			return self.emitChoiceError("Can't switch: The active Pokémon is trapped", {"pokemon": pokemon, "update": _f4})
		elif pokemon.maybeTrapped:
			JS.setp(self.choice, "cantUndo", true)
	elif (self.requestState == "switch"):
		if not (JS.truthy(JS.getp(self.choice, "forcedSwitchesLeft"))):
			JS.throw_error(JS.error("Player somehow switched too many Pokemon", "Error"))
			return null
		JS.setp(self.choice, "forcedSwitchesLeft", JS.to_num(JS.getp(self.choice, "forcedSwitchesLeft")) - 1)
	JS.getp(self.choice, "switchIns").add(slot)
	JS.getp(self.choice, "actions").append({"choice": (("instaswitch" if (self.requestState == "switch") else "switch")), "pokemon": pokemon, "target": targetPokemon})
	return true

func pickedTeamSize():
	if _dyn.has("pickedTeamSize"):
		return JS.call_fn(_dyn["pickedTeamSize"], self, [])
	return JS.min_(self.pokemon.size(), (self.battle.ruleTable.pickedTeamSize if JS.truthy(self.battle.ruleTable.pickedTeamSize) else INF))

func chooseTeam(data = null):
	if _dyn.has("chooseTeam"):
		return JS.call_fn(_dyn["chooseTeam"], self, [data])
	if (not (self.requestState == "teampreview")):
		return self.emitChoiceError("Can't choose for Team Preview: You're not in a Team Preview phase")
	var ruleTable = self.battle.ruleTable
	var isBracketed = false
	var teamData = data
	if (((null if JS.nullish(data) else JS.call_method(data, "startsWith", ["["]))) and (data.ends_with("]"))):
		isBracketed = true
		teamData = JS.str_slice(data, 1, -1).strip_edges()
	var _f1 = func(datum = null):
		return (JS.parse_int(datum) - 1)
	var positions = (JS.map(JS.split(teamData, ("," if ((((isBracketed) or (teamData.contains(",")))) or ((self.pokemon.size() >= 10))) else "")), _f1) if teamData else ([] + JS.iter(range(self.pokemon.size()))))
	var pickedTeamSize = self.pickedTeamSize()
	if not (isBracketed):
		JS.splice(positions, pickedTeamSize, null, [])
	if (positions.size() < pickedTeamSize):
		var i = 0
		while (i < pickedTeamSize):
			if not (JS.includes(positions, i)):
				positions.append(i)
			if (positions.size() >= pickedTeamSize):
				break
			i = i + 1
	if (not JS.seq(positions.size(), pickedTeamSize)):
		return self.emitChoiceError(("Can't choose for Team Preview: You must choose exactly " + JS.string(pickedTeamSize) + " Pokémon"))
	var _it2 = JS.iter(JS.entries_of(positions))
	var _i3 = 0
	while _i3 < _it2.size():
		var _t4 = _it2[_i3]
		var index = JS.getp(_t4, 0)
		var pos = JS.getp(_t4, 1)
		_i3 += 1
		if ((((JS.is_nan_(pos)) or ((pos < 0)))) or ((pos >= self.pokemon.size()))):
			return self.emitChoiceError(("Can't choose for Team Preview: You do not have a Pokémon in slot " + JS.string((pos + 1))))
		if (not JS.seq(JS.index_of(positions, pos), index)):
			return self.emitChoiceError(("Can't choose for Team Preview: The Pokémon in slot " + JS.string((pos + 1)) + " can only switch in once"))
	var result = (null if JS.nullish(ruleTable.onChooseTeam) else JS.call_fn(JS.getp(ruleTable.onChooseTeam, 0), self.battle, [positions, self.pokemon, (not data)]))
	if JS.truthy(result):
		if (JS.type_of(result) == "string"):
			return self.emitChoiceError(("Can't choose for Team Preview: " + result))
		if (result.size() < pickedTeamSize):
			JS.throw_error(JS.error(("onChooseTeam from " + JS.getp(ruleTable.onChooseTeam, 1) + " returned a team of size " + JS.string(result.size()) + ", which is less than the required size of " + JS.string(pickedTeamSize)), "Error"))
			return null
		positions = JS.arr_slice(result, 0, pickedTeamSize)
	var _it5 = JS.iter(JS.entries_of(positions))
	var _i6 = 0
	while _i6 < _it5.size():
		var _t7 = _it5[_i6]
		var index_2 = JS.getp(_t7, 0)
		var pos_2 = JS.getp(_t7, 1)
		_i6 += 1
		JS.getp(self.choice, "switchIns").add(pos_2)
		JS.getp(self.choice, "actions").append({"choice": "team", "index": index_2, "pokemon": JS.getp(self.pokemon, pos_2), "priority": (-index_2)})
	return true

func chooseShift():
	if _dyn.has("chooseShift"):
		return JS.call_fn(_dyn["chooseShift"], self, [])
	var index = self.getChoiceIndex()
	if (index >= self.active.size()):
		return self.emitChoiceError(("Can't shift: You do not have a Pokémon in slot " + JS.string((index + 1))))
	elif (not (self.requestState == "move")):
		return self.emitChoiceError("Can't shift: You can only shift during a move phase")
	elif (not (self.battle.gameType == "triples")):
		return self.emitChoiceError("Can't shift: You can only shift to the center in triples")
	elif JS.seq(index, 1):
		return self.emitChoiceError("Can't shift: You can only shift from the edge to the center")
	var pokemon = JS.getp(self.active, index)
	JS.getp(self.choice, "actions").append({"choice": "shift", "pokemon": pokemon})
	return true

func clearChoice():
	if _dyn.has("clearChoice"):
		return JS.call_fn(_dyn["clearChoice"], self, [])
	var forcedSwitches = 0
	var forcedPasses = 0
	if (self.battle.requestState == "switch"):
		var _f1 = func(pokemon = null):
			return (null if JS.nullish(pokemon) else pokemon.switchFlag)
		var canSwitchOut = JS.filter(self.active, _f1).size()
		var canSwitchIn = self.battle.canSwitch(self)
		forcedSwitches = JS.min_(canSwitchOut, canSwitchIn)
		forcedPasses = (canSwitchOut - forcedSwitches)
	var _f2 = func(action = null):
		return JS.getp(action, "target").position
	var switchIns = JS.map(self.battle.queue.getSwitches(self), _f2)
	self.choice = {"cantUndo": false, "error": "", "actions": [], "forcedSwitchesLeft": forcedSwitches, "forcedPassesLeft": forcedPasses, "switchIns": JSSet.new(switchIns), "zMove": false, "mega": false, "ultra": false, "dynamax": false, "terastallize": false}

func commitChoices():
	if _dyn.has("commitChoices"):
		return JS.call_fn(_dyn["commitChoices"], self, [])
	if JS.seq(self.battle.gen, 1):
		var _it1 = JS.getp(self.choice, "actions")
		var _i2 = 0
		while _i2 < _it1.size():
			var choice = _it1[_i2]
			_i2 += 1
			var pokemon = JS.getp(choice, "pokemon")
			if (((not (JS.getp(choice, "choice") == "move"))) or (not (pokemon))):
				continue
			var move = JS.getp(choice, "moveid")
			if JS.seq(move, "fight"):
				if JS.includes(["frz", "slp"], pokemon.status):
					var moveSlot = pokemon.getMoveSlot(self.lastSelectedMoveSlot)
					if JS.is_null(moveSlot):
						JS.throw_error(JS.error("moveSlot is null which shouldn't happen", "Error"))
						return null
					self.lastEnemySelectedMove = JS.getp(moveSlot, "id")
				elif JS.truthy(JS.getp(pokemon.volatiles, "partiallytrapped")):
					self.lastSelectedMove = "cannotmove"
					self.lastEnemySelectedMove = "cannotmove"
			elif JS.seq(move, "struggle"):
				self.lastSelectedMove = move
				self.lastEnemySelectedMove = move
			else:
				if (JS.type_of(JS.getp(choice, "moveSlot")) == "number"):
					self.lastSelectedMove = move
					self.lastSelectedMoveSlot = JS.getp(choice, "moveSlot")
					self.lastMove = self.battle.dex.moves.get_(move)
				var moveSlot_2 = pokemon.getMoveSlot(self.lastSelectedMoveSlot)
				if JS.is_null(moveSlot_2):
					JS.throw_error(JS.error("moveSlot is null which shouldn't happen", "Error"))
					return null
				self.lastEnemySelectedMove = JS.getp(moveSlot_2, "id")
			JS.setp(choice, "moveid", self.lastSelectedMove)
	self.battle.queue.addChoice(JS.getp(self.choice, "actions"))

func choose(input = null):
	if _dyn.has("choose"):
		return JS.call_fn(_dyn["choose"], self, [input])
	if not (self.requestState):
		return self.emitChoiceError(("Can't do anything: The game is over" if self.battle.ended else "Can't do anything: It's not your turn"))
	if JS.getp(self.choice, "cantUndo"):
		return self.emitChoiceError("Can't undo: A trapping/disabling effect would cause undo to leak information")
	self.clearChoice()
	var choiceStrings = (([input] if input.begins_with("team ") else JS.split(input, ",")))
	if (choiceStrings.size() > self.active.size()):
		return self.emitChoiceError(("Can't make choices: You sent choices for " + JS.string(choiceStrings.size()) + " Pokémon, but this is a " + self.battle.gameType + " game!"))
	var _it1 = choiceStrings
	var _i2 = 0
	while _i2 < _it1.size():
		var choiceString = _it1[_i2]
		_i2 += 1
		var _t3 = PSUtils.splitFirst(choiceString.strip_edges(), " ")
		var choiceType = JS.getp(_t3, 0)
		var data = JS.getp(_t3, 1)
		data = data.strip_edges()
		if (choiceType == "testfight"):
			choiceType = "move"
			data = "testfight"
		var _sw4 = choiceType
		if JS.seq(_sw4, "move"):
			var original = data
			var _f5 = func():
				return self.emitChoiceError(("Conflicting arguments for \"move\": " + original))
			var error = _f5
			var targetLoc = null
			var event = ""
			while true:
				if ((JS.regex("\\s(?:-|\\+)?[1-3]$", "").test(data)) and ((not JS.seq(JS.invoke(PSDexMod.toID, [data]), "conversion2")))):
					if (not (targetLoc == null)):
						return JS.invoke(error, [])
					targetLoc = JS.parse_int(JS.str_slice(data, -2))
					data = JS.str_slice(data, 0, -2).strip_edges()
				elif data.ends_with(" mega"):
					if event:
						return JS.invoke(error, [])
					event = "mega"
					data = JS.str_slice(data, 0, -5)
				elif data.ends_with(" megax"):
					if event:
						return JS.invoke(error, [])
					event = "megax"
					data = JS.str_slice(data, 0, -6)
				elif data.ends_with(" megay"):
					if event:
						return JS.invoke(error, [])
					event = "megay"
					data = JS.str_slice(data, 0, -6)
				elif data.ends_with(" zmove"):
					if event:
						return JS.invoke(error, [])
					event = "zmove"
					data = JS.str_slice(data, 0, -6)
				elif data.ends_with(" ultra"):
					if event:
						return JS.invoke(error, [])
					event = "ultra"
					data = JS.str_slice(data, 0, -6)
				elif data.ends_with(" dynamax"):
					if event:
						return JS.invoke(error, [])
					event = "dynamax"
					data = JS.str_slice(data, 0, -8)
				elif data.ends_with(" gigantamax"):
					if event:
						return JS.invoke(error, [])
					event = "dynamax"
					data = JS.str_slice(data, 0, -11)
				elif data.ends_with(" max"):
					if event:
						return JS.invoke(error, [])
					event = "dynamax"
					data = JS.str_slice(data, 0, -4)
				elif data.ends_with(" terastal"):
					if event:
						return JS.invoke(error, [])
					event = "terastallize"
					data = JS.str_slice(data, 0, -9)
				elif data.ends_with(" terastallize"):
					if event:
						return JS.invoke(error, [])
					event = "terastallize"
					data = JS.str_slice(data, 0, -13)
				else:
					break
			if not (self.chooseMove(data, targetLoc, event)):
				return false
		elif JS.seq(_sw4, "switch"):
			if not (self.chooseSwitch(data)):
				return false
		elif JS.seq(_sw4, "shift"):
			if data:
				return self.emitChoiceError(("Unrecognized data after \"shift\": " + data))
			if not (self.chooseShift()):
				return false
		elif JS.seq(_sw4, "team"):
			if not (self.chooseTeam(data)):
				return false
		elif JS.seq(_sw4, "pass") or JS.seq(_sw4, "skip"):
			if data:
				return self.emitChoiceError(("Unrecognized data after \"pass\": " + data))
			if not (self.choosePass()):
				return false
		elif JS.seq(_sw4, "auto") or JS.seq(_sw4, "default"):
			if not (self.autoChoose()):
				return false
		else:
			self.emitChoiceError(("Unrecognized choice: " + choiceString))
	return (not JS.getp(self.choice, "error"))

func getChoiceIndex(isPass = null):
	if _dyn.has("getChoiceIndex"):
		return JS.call_fn(_dyn["getChoiceIndex"], self, [isPass])
	var index = JS.getp(self.choice, "actions").size()
	if not (isPass):
		var _sw1 = self.requestState
		if JS.seq(_sw1, "move"):
			while (((index < self.active.size())) and (((JS.getp(self.active, index).fainted) or (JS.truthy(JS.getp(JS.getp(self.active, index).volatiles, "commanding")))))):
				self.choosePass()
				index = index + 1
		elif JS.seq(_sw1, "switch"):
			while (((index < self.active.size())) and (not (JS.truthy(JS.getp(self.active, index).switchFlag)))):
				self.choosePass()
				index = index + 1
	return index

func choosePass():
	if _dyn.has("choosePass"):
		return JS.call_fn(_dyn["choosePass"], self, [])
	var index = self.getChoiceIndex(true)
	if (index >= self.active.size()):
		return false
	var pokemon = JS.getp(self.active, index)
	var _sw1 = self.requestState
	if JS.seq(_sw1, "switch"):
		if JS.truthy(pokemon.switchFlag):
			if not (JS.truthy(JS.getp(self.choice, "forcedPassesLeft"))):
				return self.emitChoiceError(("Can't pass: You need to switch in a Pokémon to replace " + pokemon.name))
			JS.setp(self.choice, "forcedPassesLeft", JS.to_num(JS.getp(self.choice, "forcedPassesLeft")) - 1)
	elif JS.seq(_sw1, "move"):
		if ((not (pokemon.fainted)) and (not (JS.truthy(JS.getp(pokemon.volatiles, "commanding"))))):
			return self.emitChoiceError(("Can't pass: Your " + pokemon.name + " must make a move (or switch)"))
	else:
		return self.emitChoiceError("Can't pass: Not a move or switch request")
	JS.getp(self.choice, "actions").append({"choice": "pass"})
	return true

func autoChoose():
	if _dyn.has("autoChoose"):
		return JS.call_fn(_dyn["autoChoose"], self, [])
	if (self.requestState == "teampreview"):
		if not (self.isChoiceDone()):
			self.chooseTeam()
	elif (self.requestState == "switch"):
		var i = 0
		while not (self.isChoiceDone()):
			if not (self.chooseSwitch()):
				JS.throw_error(JS.error(("autoChoose switch crashed: " + JS.getp(self.choice, "error")), "Error"))
				return null
			i = i + 1
			if (i > 10):
				JS.throw_error(JS.error("autoChoose failed: infinite looping", "Error"))
				return null
	elif (self.requestState == "move"):
		var i_2 = 0
		while not (self.isChoiceDone()):
			if not (self.chooseMove()):
				JS.throw_error(JS.error(("autoChoose crashed: " + JS.getp(self.choice, "error")), "Error"))
				return null
			i_2 = i_2 + 1
			if (i_2 > 10):
				JS.throw_error(JS.error("autoChoose failed: infinite looping", "Error"))
				return null
	return true

func destroy():
	if _dyn.has("destroy"):
		return JS.call_fn(_dyn["destroy"], self, [])
	var _it1 = self.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if pokemon:
			pokemon.destroy()
	var _it3 = JS.getp(self.choice, "actions")
	var _i4 = 0
	while _i4 < _it3.size():
		var action = _it3[_i4]
		_i4 += 1
		JS.del(action, "side")
		JS.del(action, "pokemon")
		JS.del(action, "target")
	JS.setp(self.choice, "actions", [])
	self.pokemon = []
	self.active = []
	self.foe = JS.NULL
	JS.setp((self), "battle", JS.NULL)

