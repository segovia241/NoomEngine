class_name PSPokemonSources
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/team-validator.ts (PokemonSources).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var sources = null
var sourcesBefore = null
var sourcesAfter = null
var isHidden = null
var limitedEggMoves = null
var possiblyLimitedEggMoves = null
var tradebackLimitedEggMoves = null
var levelUpEggMoves = null
var pomegEggMoves = null
var pomegEventEgg = null
var eventOnlyMinSourceGen = null
var learnsetDomain = null
var goIncompatibleMoves = null
var moveEvoCarryCount = null
var babyOnly = null
var sketchMove = null
var dreamWorldMoveCount = null
var hm = null
var isFromPokemonGo = null
var pokemonGoSource = null
var restrictiveMoves = null
var restrictedMove = null
const _CTOR_FIELDS_PSPokemonSources = {"dreamWorldMoveCount": true, "isHidden": true, "limitedEggMoves": true, "moveEvoCarryCount": true, "sources": true, "sourcesAfter": true, "sourcesBefore": true}

func _init(sourcesBefore = null, sourcesAfter = null) -> void:
	if PSObject._skip_init:
		return
	if sourcesBefore == null:
		sourcesBefore = 0
	if sourcesAfter == null:
		sourcesAfter = 0
	self.sources = []
	self.sourcesBefore = sourcesBefore
	self.sourcesAfter = sourcesAfter
	self.isHidden = JS.NULL
	self.limitedEggMoves = null
	self.moveEvoCarryCount = 0
	self.dreamWorldMoveCount = 0

func size():
	if JS.truthy(self.sourcesBefore):
		return INF
	return self.sources.size()

func add(source = null, limitedEggMove = null):
	if (not JS.seq(JS.getp(self.sources, (self.sources.size() - 1)), source)):
		self.sources.append(source)
	if JS.truthy(limitedEggMove):
		if (JS.substr(source, 0, 3) == "1ET"):
			self.tradebackLimitedEggMoves = [limitedEggMove]
	if ((JS.truthy(limitedEggMove)) and ((not JS.is_null(self.limitedEggMoves)))):
		self.limitedEggMoves = [limitedEggMove]
	elif JS.is_null(limitedEggMove):
		self.limitedEggMoves = JS.NULL

func addGen(sourceGen = null):
	self.sourcesBefore = JS.max_(self.sourcesBefore, sourceGen)
	self.limitedEggMoves = JS.NULL

func minSourceGen():
	if JS.truthy(self.eventOnlyMinSourceGen):
		return self.eventOnlyMinSourceGen
	if JS.truthy(self.sourcesBefore):
		return (self.sourcesAfter if JS.truthy(self.sourcesAfter) else 1)
	var min_ = 10
	var _it1 = self.sources
	var _i2 = 0
	while _i2 < _it1.size():
		var source = _it1[_i2]
		_i2 += 1
		var sourceGen = JS.parse_int(JS.char_at(source, 0))
		if (sourceGen < min_):
			min_ = sourceGen
	if JS.seq(min_, 10):
		return 0
	return min_

func maxSourceGen():
	var max_ = self.sourcesBefore
	var _it1 = self.sources
	var _i2 = 0
	while _i2 < _it1.size():
		var source = _it1[_i2]
		_i2 += 1
		var sourceGen = JS.parse_int(JS.char_at(source, 0))
		if (sourceGen > max_):
			max_ = sourceGen
	return max_

func intersectWith(other = null):
	if ((self.pomegEventEgg) and (JS.truthy(other.pomegEggMoves))):
		var newSources = []
		var _it1 = other.sources
		var _i2 = 0
		while _i2 < _it1.size():
			var source = _it1[_i2]
			_i2 += 1
			newSources.append((self.pomegEventEgg if (JS.substr(source, 0, 2) == "3E") else source))
		other.sources = newSources
	elif ((other.pomegEventEgg) and ((not JS.is_null(self.pomegEventEgg)))):
		var newSources_2 = []
		var _it3 = self.sources
		var _i4 = 0
		while _i4 < _it3.size():
			var source_2 = _it3[_i4]
			_i4 += 1
			newSources_2.append((other.pomegEventEgg if (JS.substr(source_2, 0, 2) == "3E") else source_2))
		self.sources = newSources_2
		self.pomegEventEgg = other.pomegEventEgg
	elif ((not (JS.truthy(other.pomegEggMoves))) and (not (JS.truthy(other.sourcesBefore)))):
		self.pomegEventEgg = JS.NULL
	if ((JS.truthy(other.sourcesBefore)) or (JS.truthy(self.sourcesBefore))):
		if (JS.to_num(other.sourcesBefore) > JS.to_num(self.sourcesBefore)):
			var _it5 = self.sources
			var _i6 = 0
			while _i6 < _it5.size():
				var source_3 = _it5[_i6]
				_i6 += 1
				var sourceGen = JS.parse_int(JS.char_at(source_3, 0))
				if (sourceGen <= JS.to_num(other.sourcesBefore)):
					other.sources.append(source_3)
		elif (JS.to_num(self.sourcesBefore) > JS.to_num(other.sourcesBefore)):
			var _it7 = other.sources
			var _i8 = 0
			while _i8 < _it7.size():
				var source_4 = _it7[_i8]
				_i8 += 1
				var sourceGen_2 = JS.parse_int(JS.char_at(source_4, 0))
				if (sourceGen_2 <= JS.to_num(self.sourcesBefore)):
					self.sources.append(source_4)
		self.sourcesBefore = JS.min_(other.sourcesBefore, self.sourcesBefore)
	if JS.truthy(self.sources.size()):
		if JS.truthy(other.sources.size()):
			var sourcesSet = JSSet.new(other.sources)
			var _f9 = func(source_5 = null):
				return sourcesSet.has(source_5)
			var intersectSources = JS.filter(self.sources, _f9)
			self.sources = intersectSources
		else:
			self.sources = []
	if ((JS.truthy(other.restrictedMove)) and ((not JS.seq(other.restrictedMove, self.restrictedMove)))):
		if JS.truthy(self.restrictedMove):
			self.sources = []
			self.sourcesBefore = 0
		else:
			self.restrictedMove = other.restrictedMove
	if JS.truthy(other.limitedEggMoves):
		if not (JS.truthy(self.limitedEggMoves)):
			self.limitedEggMoves = other.limitedEggMoves
		else:
			JS.push(self.limitedEggMoves, JS.iter(other.limitedEggMoves))
	if JS.truthy(other.possiblyLimitedEggMoves):
		if not (JS.truthy(self.possiblyLimitedEggMoves)):
			self.possiblyLimitedEggMoves = other.possiblyLimitedEggMoves
		else:
			JS.push(self.possiblyLimitedEggMoves, JS.iter(other.possiblyLimitedEggMoves))
	if JS.truthy(other.tradebackLimitedEggMoves):
		if not (JS.truthy(self.tradebackLimitedEggMoves)):
			self.tradebackLimitedEggMoves = other.tradebackLimitedEggMoves
		else:
			JS.push(self.tradebackLimitedEggMoves, JS.iter(other.tradebackLimitedEggMoves))
	if JS.truthy(other.levelUpEggMoves):
		if not (JS.truthy(self.levelUpEggMoves)):
			self.levelUpEggMoves = other.levelUpEggMoves
		else:
			JS.push(self.levelUpEggMoves, JS.iter(other.levelUpEggMoves))
	if JS.truthy(other.pomegEggMoves):
		if not (JS.truthy(self.pomegEggMoves)):
			self.pomegEggMoves = other.pomegEggMoves
		else:
			JS.push(self.pomegEggMoves, JS.iter(other.pomegEggMoves))
	if JS.truthy(other.learnsetDomain):
		if not (JS.truthy(self.learnsetDomain)):
			self.learnsetDomain = other.learnsetDomain
		else:
			var _f10 = func(source_6 = null):
				return (null if JS.nullish(other.learnsetDomain) else JS.call_method(other.learnsetDomain, "includes", [source_6]))
			JS.filter(self.learnsetDomain, _f10)
	if ((JS.truthy(self.possiblyLimitedEggMoves)) and (not (JS.truthy(self.sourcesBefore)))):
		var _f11 = func(source_7 = null):
			return (JS.char_at(source_7, 1) == "E")
		var eggSources = JS.filter(self.sources, _f11)
		var minEggGen = JS.parse_int(JS.getp(eggSources, 0))
		var _it12 = eggSources
		var _i13 = 0
		while _i13 < _it12.size():
			var source_8 = _it12[_i13]
			_i13 += 1
			minEggGen = JS.min_(minEggGen, JS.parse_int(JS.char_at(source_8, 0)))
		if JS.truthy(minEggGen):
			var _it14 = self.possiblyLimitedEggMoves
			var _i15 = 0
			while _i15 < _it14.size():
				var eggMoveAndGen = _it14[_i15]
				_i15 += 1
				if not (JS.truthy(self.limitedEggMoves)):
					self.limitedEggMoves = []
				if (JS.parse_int(JS.call_method(eggMoveAndGen, "charAt", [0])) < minEggGen):
					var eggMove = JS.invoke(PSDexMod.toID, [JS.call_method(eggMoveAndGen, "substr", [1])])
					if not (JS.includes(self.limitedEggMoves, eggMove)):
						self.limitedEggMoves.append(eggMove)
	var eggTradebackLegal = false
	var _it16 = self.sources
	var _i17 = 0
	while _i17 < _it16.size():
		var source_9 = _it16[_i17]
		_i17 += 1
		if (JS.substr(source_9, 0, 3) == "1ET"):
			eggTradebackLegal = true
			break
	if ((not (eggTradebackLegal)) and (JS.truthy(self.tradebackLimitedEggMoves))):
		var _it18 = self.tradebackLimitedEggMoves
		var _i19 = 0
		while _i19 < _it18.size():
			var eggMove_2 = _it18[_i19]
			_i19 += 1
			if not (JS.truthy(self.limitedEggMoves)):
				self.limitedEggMoves = []
			if not (JS.includes(self.limitedEggMoves, eggMove_2)):
				self.limitedEggMoves.append(eggMove_2)
	self.moveEvoCarryCount = self.moveEvoCarryCount + other.moveEvoCarryCount
	self.dreamWorldMoveCount = self.dreamWorldMoveCount + other.dreamWorldMoveCount
	if (JS.to_num(other.sourcesAfter) > JS.to_num(self.sourcesAfter)):
		self.sourcesAfter = other.sourcesAfter
	if other.isHidden:
		self.isHidden = true
	var _f20 = func(source_10 = null):
		return (source_10 == "8V")
	if (((((JS.to_num(other.sourcesBefore) < 8)) and (not (JS.some(other.sources, _f20))))) and (JS.truthy(self.restrictiveMoves))):
		self.addGoIncompatibleMove(JS.getp(self.restrictiveMoves, (self.restrictiveMoves.size() - 1)))

func addGoIncompatibleMove(move = null):
	if not (JS.truthy(self.goIncompatibleMoves)):
		self.goIncompatibleMoves = []
	if move:
		self.goIncompatibleMoves.append(move)
	self.isFromPokemonGo = false

