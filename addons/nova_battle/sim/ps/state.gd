class_name PSState
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/state.ts (State).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var REFERABLE = null

func serializeBattle(battle = null):
	var state = self.serialize(battle, PSStateMod.BATTLE, battle)
	JS.setp(state, "field", self.serializeField(battle.field))
	JS.setp(state, "sides", JS.new_array([battle.sides.size()]))
	var _it1 = JS.iter(JS.entries_of(battle.sides))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var side = JS.getp(_t3, 1)
		_i2 += 1
		JS.setp(JS.getp(state, "sides"), i, self.serializeSide(side))
	JS.setp(state, "prng", JS.call_method(battle.prng, "getSeed", []))
	JS.setp(state, "hints", JS.array_from(battle.hints))
	JS.setp(state, "log", battle.log)
	JS.setp(state, "queue", self.serializeWithRefs(battle.queue.list, battle))
	JS.setp(state, "formatid", JS.getp(battle.format, "id"))
	return state

func deserializeBattle(serialized = null):
	var state = (JS.json_parse(serialized) if (JS.type_of(serialized) == "string") else serialized)
	var options = {"formatid": JS.getp(state, "formatid"), "seed": JS.getp(state, "prngSeed"), "rated": JS.getp(state, "rated"), "debug": JS.getp(state, "debugMode"), "deserialized": true, "strictChoices": JS.getp(state, "strictChoices")}
	var _it1 = JS.iter(JS.getp(state, "sides"))
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		var team = JS.call_method(JS.getp(side, "team"), "split", [("," if (JS.to_num(JS.getp(JS.getp(side, "team"), "length")) > 9) else "")])
		var _f3 = func(p = null):
			return JS.getp(JS.getp(JS.getp(side, "pokemon"), (JS.to_num(p) - 1)), "set")
		JS.setp(options, JS.getp(side, "id"), {"name": JS.getp(side, "name"), "avatar": JS.getp(side, "avatar"), "team": JS.call_method(team, "map", [_f3])})
	var battle = PSBattle.new(options)
	var _it4 = JS.iter(JS.call_method(JS.getp(state, "sides"), "entries", []))
	var _i5 = 0
	while _i5 < _it4.size():
		var _t6 = _it4[_i5]
		var i = JS.getp(_t6, 0)
		var s = JS.getp(_t6, 1)
		_i5 += 1
		var side_2 = JS.getp(battle.sides, i)
		var ordered = JS.new_array([side_2.pokemon.size()])
		var team_2 = JS.call_method(JS.getp(s, "team"), "split", [("," if (JS.to_num(JS.getp(JS.getp(s, "team"), "length")) > 9) else "")])
		var _it7 = JS.iter(JS.call_method(team_2, "entries", []))
		var _i8 = 0
		while _i8 < _it7.size():
			var _t9 = _it7[_i8]
			var j = JS.getp(_t9, 0)
			var pos = JS.getp(_t9, 1)
			_i8 += 1
			JS.setp(ordered, (JS.to_num(pos) - 1), JS.getp(side_2.pokemon, j))
		side_2.pokemon = ordered
	self.deserialize(state, battle, PSStateMod.BATTLE, battle)
	self.deserializeField(JS.getp(state, "field"), battle.field)
	var activeRequests = false
	var _it10 = JS.iter(JS.call_method(JS.getp(state, "sides"), "entries", []))
	var _i11 = 0
	while _i11 < _it10.size():
		var _t12 = _it10[_i11]
		var i_2 = JS.getp(_t12, 0)
		var side_3 = JS.getp(_t12, 1)
		_i11 += 1
		self.deserializeSide(side_3, JS.getp(battle.sides, i_2))
		activeRequests = ((activeRequests) or ((JS.getp(side_3, "activeRequest") == null)))
	if activeRequests:
		var requests = battle.getRequests(battle.requestState)
		var _it13 = JS.iter(JS.call_method(JS.getp(state, "sides"), "entries", []))
		var _i14 = 0
		while _i14 < _it13.size():
			var _t15 = _it13[_i14]
			var i_3 = JS.getp(_t15, 0)
			var side_4 = JS.getp(_t15, 1)
			_i14 += 1
			JS.getp(battle.sides, i_3).activeRequest = (JS.NULL if JS.is_null(JS.getp(side_4, "activeRequest")) else JS.getp(requests, i_3))
	battle.prng = PSPRNG.new(JS.getp(state, "prng"))
	var queue = self.deserializeWithRefs(JS.getp(state, "queue"), battle)
	battle.queue.list = queue
	JS.setp((battle), "hints", JSSet.new(JS.getp(state, "hints")))
	JS.setp((battle), "log", JS.getp(state, "log"))
	return battle

func normalize(state = null):
	JS.setp(state, "log", self.normalizeLog(JS.getp(state, "log")))
	return state

func normalizeLog(log = null):
	if not (JS.truthy(log)):
		return log
	var _f1 = func(line = null):
		return ("|t:|" if line.begins_with("|t:|") else line)
	var normalized = JS.map(((JS.split(log, "\n") if (JS.type_of(log) == "string") else log)), _f1)
	return ((JS.join(normalized, "\n") if (JS.type_of(log) == "string") else normalized))

func serializeField(field = null):
	return self.serialize(field, PSStateMod.FIELD, field.battle)

func deserializeField(state = null, field = null):
	self.deserialize(state, field, PSStateMod.FIELD, field.battle)

func serializeSide(side = null):
	var state = self.serialize(side, PSStateMod.SIDE, side.battle)
	JS.setp(state, "pokemon", JS.new_array([side.pokemon.size()]))
	var team = JS.new_array([side.pokemon.size()])
	var _it1 = JS.iter(JS.entries_of(side.pokemon))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var pokemon = JS.getp(_t3, 1)
		_i2 += 1
		JS.setp(JS.getp(state, "pokemon"), i, self.serializePokemon(pokemon))
		JS.setp(team, JS.index_of(side.team, pokemon.set_), (i + 1))
	JS.setp(state, "team", JS.join(team, ("," if (team.size() > 9) else "")))
	JS.setp(state, "choice", self.serializeChoice(side.choice, side.battle))
	if JS.is_null(side.activeRequest):
		JS.setp(state, "activeRequest", JS.NULL)
	return state

func deserializeSide(state = null, side = null):
	self.deserialize(state, side, PSStateMod.SIDE, side.battle)
	var _it1 = JS.iter(JS.call_method(JS.getp(state, "pokemon"), "entries", []))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var pokemon = JS.getp(_t3, 1)
		_i2 += 1
		self.deserializePokemon(pokemon, JS.getp(side.pokemon, i))
	self.deserializeChoice(JS.getp(state, "choice"), side.choice, side.battle)

func serializePokemon(pokemon = null):
	var state = self.serialize(pokemon, PSStateMod.POKEMON, pokemon.battle)
	JS.setp(state, "set", pokemon.set_)
	var _f1 = func(ms = null, i = null):
		return JS.seq(ms, JS.getp(pokemon.moveSlots, i))
	if (((not JS.seq(pokemon.baseMoveSlots.size(), pokemon.moveSlots.size()))) or (not (JS.every(pokemon.baseMoveSlots, _f1)))):
		JS.setp(state, "baseMoveSlots", self.serializeWithRefs(pokemon.baseMoveSlots, pokemon.battle))
	return state

func deserializePokemon(state = null, pokemon = null):
	self.deserialize(state, pokemon, PSStateMod.POKEMON, pokemon.battle)
	JS.setp((pokemon), "set", JS.getp(state, "set"))
	var baseMoveSlots = null
	if JS.truthy(JS.getp(state, "baseMoveSlots")):
		baseMoveSlots = self.deserializeWithRefs(JS.getp(state, "baseMoveSlots"), pokemon.battle)
		var _it1 = JS.iter(JS.call_method(baseMoveSlots, "entries", []))
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var i = JS.getp(_t3, 0)
			var baseMoveSlot = JS.getp(_t3, 1)
			_i2 += 1
			var moveSlot = JS.getp(pokemon.moveSlots, i)
			if ((JS.seq(JS.getp(moveSlot, "id"), JS.getp(baseMoveSlot, "id"))) and (not (JS.getp(moveSlot, "virtual")))):
				JS.setp(baseMoveSlots, i, moveSlot)
	else:
		baseMoveSlots = JS.arr_slice(pokemon.moveSlots)
	JS.setp((pokemon), "baseMoveSlots", baseMoveSlots)
	if (JS.getp(state, "showCure") == null):
		pokemon.showCure = null

func serializeChoice(choice = null, battle = null):
	var state = self.serialize(choice, PSStateMod.CHOICE, battle)
	JS.setp(state, "switchIns", JS.array_from(JS.getp(choice, "switchIns")))
	return state

func deserializeChoice(state = null, choice = null, battle = null):
	self.deserialize(state, choice, PSStateMod.CHOICE, battle)
	JS.setp(choice, "switchIns", JSSet.new(JS.getp(state, "switchIns")))

func isActiveMove(obj = null):
	return ((JS.call_method(obj, "hasOwnProperty", ["hit"])) and (((JS.call_method(obj, "hasOwnProperty", ["id"])) or (JS.call_method(obj, "hasOwnProperty", ["move"])))))

func serializeActiveMove(move = null, battle = null):
	var base = battle.dex.moves.get_(JS.getp(move, "id"))
	var skip = JSSet.new(PSStateMod.ACTIVE_MOVE)
	var _it1 = JS.entries(base)
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var key = JS.getp(_t3, 0)
		var value = JS.getp(_t3, 1)
		_i2 += 1
		if (((JS.type_of(value) == "object")) or (JS.seq(JS.getp(move, key), value))):
			skip.add(key)
	var state = self.serialize(move, skip, battle)
	JS.setp(state, "move", ("[Move:" + JS.string(JS.getp(move, "id")) + "]"))
	return state

func deserializeActiveMove(state = null, battle = null):
	var move = battle.dex.getActiveMove(self.fromRef(JS.getp(state, "move"), battle))
	self.deserialize(state, move, PSStateMod.ACTIVE_MOVE, battle)
	return move

func serializeWithRefs(obj = null, battle = null):
	var _sw1 = JS.type_of(obj)
	if JS.seq(_sw1, "function"):
		return null
	elif JS.seq(_sw1, "undefined") or JS.seq(_sw1, "boolean") or JS.seq(_sw1, "number") or JS.seq(_sw1, "string"):
		return obj
	elif JS.seq(_sw1, "object"):
		if JS.is_null(obj):
			return JS.NULL
		if (obj is Array):
			var arr = JS.new_array([obj.size()])
			var _it2 = JS.iter(JS.entries_of(obj))
			var _i3 = 0
			while _i3 < _it2.size():
				var _t4 = _it2[_i3]
				var i = JS.getp(_t4, 0)
				var o = JS.getp(_t4, 1)
				_i3 += 1
				JS.setp(arr, i, self.serializeWithRefs(o, battle))
			return arr
		if self.isActiveMove(obj):
			return self.serializeActiveMove(obj, battle)
		if self.isReferable(obj):
			return self.toRef(obj)
		if (not JS.seq(JS.getp(obj, "constructor"), JS.OBJECT_CTOR)):
			JS.throw_error(JS.error(("Unsupported type " + JS.getp(JS.getp(obj, "constructor"), "name") + ": " + JS.string(obj)), "TypeError"))
			return null
		var o_2 = {}
		var _it5 = JS.entries(obj)
		var _i6 = 0
		while _i6 < _it5.size():
			var _t7 = _it5[_i6]
			var key = JS.getp(_t7, 0)
			var value = JS.getp(_t7, 1)
			_i6 += 1
			JS.setp(o_2, key, self.serializeWithRefs(value, battle))
		return o_2
	else:
		JS.throw_error(JS.error(("Unexpected typeof === '" + JS.type_of(obj) + "': " + JS.string(obj)), "TypeError"))
		return null

func deserializeWithRefs(obj = null, battle = null):
	var _sw1 = JS.type_of(obj)
	if JS.seq(_sw1, "undefined") or JS.seq(_sw1, "boolean") or JS.seq(_sw1, "number"):
		return obj
	elif JS.seq(_sw1, "string"):
		var _t2 = self.fromRef(obj, battle)
		return (_t2 if JS.truthy(_t2) else obj)
	elif JS.seq(_sw1, "object"):
		if JS.is_null(obj):
			return JS.NULL
		if (obj is Array):
			var arr = JS.new_array([obj.size()])
			var _it3 = JS.iter(JS.entries_of(obj))
			var _i4 = 0
			while _i4 < _it3.size():
				var _t5 = _it3[_i4]
				var i = JS.getp(_t5, 0)
				var o = JS.getp(_t5, 1)
				_i4 += 1
				JS.setp(arr, i, self.deserializeWithRefs(o, battle))
			return arr
		if self.isActiveMove(obj):
			return self.deserializeActiveMove(obj, battle)
		var o_2 = {}
		var _it6 = JS.entries(obj)
		var _i7 = 0
		while _i7 < _it6.size():
			var _t8 = _it6[_i7]
			var key = JS.getp(_t8, 0)
			var value = JS.getp(_t8, 1)
			_i7 += 1
			JS.setp(o_2, key, self.deserializeWithRefs(value, battle))
		return o_2
	elif true:
		JS.throw_error(JS.error(("Unexpected typeof === '" + JS.type_of(obj) + "': " + JS.string(obj)), "TypeError"))
		return null

func isReferable(obj = null):
	if not (JS.truthy(self.REFERABLE)):
		self.REFERABLE = JSSet.new([PSBattle, PSField, PSSide, PSPokemon, PSDexMod.Dex.Condition, PSDexMod.Dex.Ability, PSDexMod.Dex.Item, PSDexMod.Dex.Move, PSDexMod.Dex.Species])
	return self.REFERABLE.has(JS.getp(obj, "constructor"))

func toRef(obj = null):
	var id = ((obj.side.id + JS.getp(PSStateMod.POSITIONS, obj.position)) if (obj is PSPokemon) else (JS.string(JS.getp(obj, "id"))))
	return ("[" + JS.getp(JS.getp(obj, "constructor"), "name") + (":" if id else "") + id + "]")

func fromRef(ref = null, battle = null):
	if ((not (ref.begins_with("["))) and (not (ref.ends_with("]")))):
		return null
	ref = JS.substring(ref, 1, (ref.length() - 1))
	if (ref == "Battle"):
		return battle
	if (ref == "Field"):
		return battle.field
	var _t1 = JS.split(ref, ":")
	var type = JS.getp(_t1, 0)
	var id = JS.getp(_t1, 1)
	var _sw2 = type
	if JS.seq(_sw2, "Side"):
		return JS.getp(battle.sides, (JS.to_num(JS.getp(id, 1)) - 1))
	elif JS.seq(_sw2, "Pokemon"):
		return JS.getp(JS.getp(battle.sides, (JS.to_num(JS.getp(id, 1)) - 1)).pokemon, PSStateMod.POSITIONS.find(JS.getp(id, 2)))
	elif JS.seq(_sw2, "Ability"):
		return battle.dex.abilities.get_(id)
	elif JS.seq(_sw2, "Item"):
		return battle.dex.items.get_(id)
	elif JS.seq(_sw2, "Move"):
		return battle.dex.moves.get_(id)
	elif JS.seq(_sw2, "Condition"):
		return battle.dex.conditions.get_(id)
	elif JS.seq(_sw2, "Species"):
		return battle.dex.species.get_(id)
	else:
		return null

func serialize(obj = null, skip = null, battle = null):
	var state = {}
	var _it1 = JS.entries(obj)
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var key = JS.getp(_t3, 0)
		var value = JS.getp(_t3, 1)
		_i2 += 1
		if skip.has(key):
			continue
		var val = self.serializeWithRefs(value, battle)
		if (not (JS.type_of(val) == "undefined")):
			JS.setp(state, key, val)
	return state

func deserialize(state = null, obj = null, skip = null, battle = null):
	var _it1 = JS.entries(state)
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var key = JS.getp(_t3, 0)
		var value = JS.getp(_t3, 1)
		_i2 += 1
		if skip.has(key):
			continue
		JS.setp(obj, key, self.deserializeWithRefs(value, battle))

