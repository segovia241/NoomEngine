class_name PSBattleQueue
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/battle-queue.ts (BattleQueue).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var battle = null
var list = null
const _CTOR_FIELDS_PSBattleQueue = {"battle": true, "list": true}

func _init(battle = null) -> void:
	if PSObject._skip_init:
		return
	self.battle = battle
	self.list = []
	var queueScripts = (JS.getp(battle.format, "queue") if JS.truthy(JS.getp(battle.format, "queue")) else JS.getp(JS.getp(battle.dex.data, "Scripts"), "queue"))
	if JS.truthy(queueScripts):
		JS.assign(self, queueScripts)

func shift():
	if _dyn.has("shift"):
		return JS.call_fn(_dyn["shift"], self, [])
	return self.list.pop_front()

func peek(end = null):
	if _dyn.has("peek"):
		return JS.call_fn(_dyn["peek"], self, [end])
	return JS.getp(self.list, ((self.list.size() - 1) if end else 0))

func push(action = null):
	if _dyn.has("push"):
		return JS.call_fn(_dyn["push"], self, [action])
	return JS.push(self.list, [action])

func unshift(action = null):
	if _dyn.has("unshift"):
		return JS.call_fn(_dyn["unshift"], self, [action])
	return JS.unshift(self.list, [action])

func _js_iter():
	if _dyn.has("_js_iter"):
		return JS.call_fn(_dyn["_js_iter"], self, [])
	return JS.iter(self.list)

func entries():
	if _dyn.has("entries"):
		return JS.call_fn(_dyn["entries"], self, [])
	return JS.entries_of(self.list)

func resolveAction(action = null, midTurn = null):
	if _dyn.has("resolveAction"):
		return JS.call_fn(_dyn["resolveAction"], self, [action, midTurn])
	if midTurn == null:
		midTurn = false
	if not (JS.truthy(action)):
		JS.throw_error(JS.error("Action not passed to resolveAction", "Error"))
		return null
	if (JS.getp(action, "choice") == "pass"):
		return []
	var actions = [action]
	if ((not (JS.truthy(JS.getp(action, "side")))) and (JS.truthy(JS.getp(action, "pokemon")))):
		JS.setp(action, "side", JS.getp(JS.getp(action, "pokemon"), "side"))
	if ((not (JS.truthy(JS.getp(action, "move")))) and (JS.truthy(JS.getp(action, "moveid")))):
		JS.setp(action, "move", self.battle.dex.getActiveMove(JS.getp(action, "moveid")))
	if not (JS.truthy(JS.getp(action, "order"))):
		var orders = {"team": 1, "start": 2, "instaswitch": 3, "beforeTurn": 4, "beforeTurnMove": 5, "revivalblessing": 6, "runSwitch": 101, "switch": 103, "megaEvo": 104, "megaEvoX": 104, "megaEvoY": 104, "runDynamax": 105, "terastallize": 106, "priorityChargeMove": 107, "shift": 200, "residual": 300}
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
				JS.unshift(actions, (JS.iter(self.resolveAction({"choice": "beforeTurnMove", "pokemon": JS.getp(action, "pokemon"), "move": JS.getp(action, "move"), "targetLoc": JS.getp(action, "targetLoc")}))))
			if ((JS.truthy(JS.getp(action, "mega"))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "isSkyDropped", []))))):
				JS.unshift(actions, (JS.iter(self.resolveAction({"choice": "megaEvo", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "megax"))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "isSkyDropped", []))))):
				JS.unshift(actions, (JS.iter(self.resolveAction({"choice": "megaEvoX", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "megay"))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "isSkyDropped", []))))):
				JS.unshift(actions, (JS.iter(self.resolveAction({"choice": "megaEvoY", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "terastallize"))) and (not (JS.truthy(JS.getp(JS.getp(action, "pokemon"), "terastallized"))))):
				JS.unshift(actions, (JS.iter(self.resolveAction({"choice": "terastallize", "pokemon": JS.getp(action, "pokemon")}))))
			if ((JS.truthy(JS.getp(action, "maxMove"))) and (not (JS.truthy(JS.getp(JS.getp(JS.getp(action, "pokemon"), "volatiles"), "dynamax"))))):
				JS.unshift(actions, (JS.iter(self.resolveAction({"choice": "runDynamax", "pokemon": JS.getp(action, "pokemon")}))))
			if ((((not (JS.truthy(JS.getp(action, "maxMove")))) and (not (JS.truthy(JS.getp(action, "zmove")))))) and (JS.truthy(JS.getp(JS.getp(action, "move"), "priorityChargeCallback")))):
				JS.unshift(actions, (JS.iter(self.resolveAction({"choice": "priorityChargeMove", "pokemon": JS.getp(action, "pokemon"), "move": JS.getp(action, "move")}))))
			JS.setp(action, "fractionalPriority", self.battle.runEvent("FractionalPriority", JS.getp(action, "pokemon"), JS.NULL, JS.getp(action, "move"), 0))
		elif JS.includes(["switch", "instaswitch"], JS.getp(action, "choice")):
			if (JS.type_of(JS.getp(JS.getp(action, "pokemon"), "switchFlag")) == "string"):
				JS.setp(action, "sourceEffect", self.battle.dex.moves.get_(JS.getp(JS.getp(action, "pokemon"), "switchFlag")))
			JS.setp(JS.getp(action, "pokemon"), "switchFlag", false)
	var _t1 = JS.seq(self.battle.gen, 7)
	var _t2 = (JS.getp(action, "mega") if (_t1) else _t1)
	var deferPriority = ((not JS.seq(JS.getp(action, "mega"), "done")) if JS.truthy(_t2) else _t2)
	if JS.truthy(JS.getp(action, "move")):
		var target = JS.NULL
		JS.setp(action, "move", self.battle.dex.getActiveMove(JS.getp(action, "move")))
		if ((((self.battle.dex.currentMod.begins_with("champions")) and (JS.seq(JS.getp(JS.getp(action, "move"), "id"), "curse")))) and (not (JS.truthy(JS.call_method(JS.getp(action, "pokemon"), "hasType", ["Ghost"]))))):
			JS.setp(JS.getp(action, "move"), "target", "self")
		if not (JS.truthy(JS.getp(action, "targetLoc"))):
			target = self.battle.getRandomTarget(JS.getp(action, "pokemon"), JS.getp(action, "move"))
			if target:
				JS.setp(action, "targetLoc", JS.call_method(JS.getp(action, "pokemon"), "getLocOf", [target]))
		JS.setp(action, "originalTarget", JS.call_method(JS.getp(action, "pokemon"), "getAtLoc", [JS.getp(action, "targetLoc")]))
	if not (JS.truthy(deferPriority)):
		self.battle.getActionSpeed(action)
	return actions

func prioritizeAction(action = null, sourceEffect = null):
	if _dyn.has("prioritizeAction"):
		return JS.call_fn(_dyn["prioritizeAction"], self, [action, sourceEffect])
	var _it1 = JS.iter(JS.entries_of(self.list))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var curAction = JS.getp(_t3, 1)
		_i2 += 1
		if JS.seq(curAction, action):
			JS.splice(self.list, i, 1, [])
			break
	JS.setp(action, "sourceEffect", sourceEffect)
	JS.setp(action, "order", 3)
	JS.unshift(self.list, [action])

func changeAction(pokemon = null, action = null):
	if _dyn.has("changeAction"):
		return JS.call_fn(_dyn["changeAction"], self, [pokemon, action])
	self.cancelAction(pokemon)
	if not (JS.truthy(JS.getp(action, "pokemon"))):
		JS.setp(action, "pokemon", pokemon)
	self.insertChoice(action)

func addChoice(choices = null):
	if _dyn.has("addChoice"):
		return JS.call_fn(_dyn["addChoice"], self, [choices])
	if not ((choices is Array)):
		choices = [choices]
	var _it1 = choices
	var _i2 = 0
	while _i2 < _it1.size():
		var choice = _it1[_i2]
		_i2 += 1
		var resolvedChoices = self.resolveAction(choice)
		JS.push(self.list, JS.iter(resolvedChoices))

func willAct():
	if _dyn.has("willAct"):
		return JS.call_fn(_dyn["willAct"], self, [])
	var _it1 = self.list
	var _i2 = 0
	while _i2 < _it1.size():
		var action = _it1[_i2]
		_i2 += 1
		if JS.includes(["move", "switch", "instaswitch", "shift"], JS.getp(action, "choice")):
			return action
	return JS.NULL

func willMove(pokemon = null):
	if _dyn.has("willMove"):
		return JS.call_fn(_dyn["willMove"], self, [pokemon])
	if pokemon.fainted:
		return JS.NULL
	var _it1 = self.list
	var _i2 = 0
	while _i2 < _it1.size():
		var action = _it1[_i2]
		_i2 += 1
		if (((JS.getp(action, "choice") == "move")) and (JS.seq(JS.getp(action, "pokemon"), pokemon))):
			return action
	return JS.NULL

func cancelAction(pokemon = null):
	if _dyn.has("cancelAction"):
		return JS.call_fn(_dyn["cancelAction"], self, [pokemon])
	var oldLength = self.list.size()
	var i = 0
	while (i < self.list.size()):
		if ((JS.seq(JS.getp(JS.getp(self.list, i), "pokemon"), pokemon)) and ((not (JS.getp(JS.getp(self.list, i), "choice") == "runSwitch")))):
			JS.splice(self.list, i, 1, [])
			i = i - 1
		i = i + 1
	return (not JS.seq(self.list.size(), oldLength))

func cancelMove(pokemon = null):
	if _dyn.has("cancelMove"):
		return JS.call_fn(_dyn["cancelMove"], self, [pokemon])
	var _it1 = JS.iter(JS.entries_of(self.list))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var action = JS.getp(_t3, 1)
		_i2 += 1
		if (((JS.getp(action, "choice") == "move")) and (JS.seq(JS.getp(action, "pokemon"), pokemon))):
			JS.splice(self.list, i, 1, [])
			return true
	return false

func willSwitch(pokemon = null):
	if _dyn.has("willSwitch"):
		return JS.call_fn(_dyn["willSwitch"], self, [pokemon])
	var _it1 = self.list
	var _i2 = 0
	while _i2 < _it1.size():
		var action = _it1[_i2]
		_i2 += 1
		if ((JS.includes(["switch", "instaswitch"], JS.getp(action, "choice"))) and (JS.seq(JS.getp(action, "pokemon"), pokemon))):
			return action
	return JS.NULL

func getSwitches(side = null):
	if _dyn.has("getSwitches"):
		return JS.call_fn(_dyn["getSwitches"], self, [side])
	var _f1 = func(action = null):
		return ((JS.includes(["switch", "instaswitch"], JS.getp(action, "choice"))) and (((not (side)) or (JS.seq(JS.getp((action), "pokemon").side, side)))))
	return JS.filter(self.list, _f1)

func insertChoice(choices = null, midTurn = null):
	if _dyn.has("insertChoice"):
		return JS.call_fn(_dyn["insertChoice"], self, [choices, midTurn])
	if midTurn == null:
		midTurn = false
	if (choices is Array):
		var _it1 = choices
		var _i2 = 0
		while _i2 < _it1.size():
			var choice = _it1[_i2]
			_i2 += 1
			self.insertChoice(choice)
		return null
	var choice_2 = choices
	if JS.truthy(JS.getp(choice_2, "pokemon")):
		JS.call_method(JS.getp(choice_2, "pokemon"), "updateSpeed", [])
	var actions = self.resolveAction(choice_2, midTurn)
	var firstIndex = JS.NULL
	var lastIndex = JS.NULL
	var _it3 = JS.iter(JS.entries_of(self.list))
	var _i4 = 0
	while _i4 < _it3.size():
		var _t5 = _it3[_i4]
		var i = JS.getp(_t5, 0)
		var curAction = JS.getp(_t5, 1)
		_i4 += 1
		var compared = self.battle.comparePriority(JS.getp(actions, 0), curAction)
		if (((compared <= 0)) and (JS.is_null(firstIndex))):
			firstIndex = i
		if (compared < 0):
			lastIndex = i
			break
	if JS.is_null(firstIndex):
		JS.push(self.list, JS.iter(actions))
	else:
		if JS.is_null(lastIndex):
			lastIndex = self.list.size()
		var index = (firstIndex if JS.seq(firstIndex, lastIndex) else self.battle.random(firstIndex, (lastIndex + 1)))
		JS.splice(self.list, index, 0, (JS.iter(actions)))

func clear():
	if _dyn.has("clear"):
		return JS.call_fn(_dyn["clear"], self, [])
	self.list = []

func debug(action = null):
	if _dyn.has("debug"):
		return JS.call_fn(_dyn["debug"], self, [action])
	if JS.truthy(action):
		return (JS.string((JS.getp(action, "order") if JS.truthy(JS.getp(action, "order")) else "")) + ":" + JS.string((JS.getp(action, "priority") if JS.truthy(JS.getp(action, "priority")) else "")) + ":" + JS.string((JS.getp(action, "speed") if JS.truthy(JS.getp(action, "speed")) else "")) + ":" + JS.string((JS.getp(action, "subOrder") if JS.truthy(JS.getp(action, "subOrder")) else "")) + " - " + JS.string(JS.getp(action, "choice")) + ((" " + JS.string(JS.getp(action, "pokemon"))) if JS.truthy(JS.getp(action, "pokemon")) else "") + ((" " + JS.string(JS.getp(action, "move"))) if JS.truthy(JS.getp(action, "move")) else ""))
	var _f1 = func(queueAction = null):
		return self.debug(queueAction)
	return (JS.join(JS.map(self.list, _f1), "\n") + "\n")

func sort():
	if _dyn.has("sort"):
		return JS.call_fn(_dyn["sort"], self, [])
	self.battle.speedSort(self.list)
	return self

