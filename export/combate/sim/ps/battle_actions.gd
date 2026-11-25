class_name PSBattleActions
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/battle-actions.ts (BattleActions).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var battle = null
var dex = null
var MAX_MOVES = null
var Z_MOVES = null
var canMegaEvoX = null
var canMegaEvoY = null
var runMegaEvoX = null
var runMegaEvoY = null
const _CTOR_FIELDS_PSBattleActions = {"MAX_MOVES": true, "Z_MOVES": true, "battle": true, "dex": true}

func _init(battle = null) -> void:
	if PSObject._skip_init:
		return
	self.MAX_MOVES = {"Flying": "Max Airstream", "Dark": "Max Darkness", "Fire": "Max Flare", "Bug": "Max Flutterby", "Water": "Max Geyser", "Status": "Max Guard", "Ice": "Max Hailstorm", "Fighting": "Max Knuckle", "Electric": "Max Lightning", "Psychic": "Max Mindstorm", "Poison": "Max Ooze", "Grass": "Max Overgrowth", "Ghost": "Max Phantasm", "Ground": "Max Quake", "Rock": "Max Rockfall", "Fairy": "Max Starfall", "Steel": "Max Steelspike", "Normal": "Max Strike", "Dragon": "Max Wyrmwind"}
	self.Z_MOVES = {"Poison": "Acid Downpour", "Fighting": "All-Out Pummeling", "Dark": "Black Hole Eclipse", "Grass": "Bloom Doom", "Normal": "Breakneck Blitz", "Rock": "Continental Crush", "Steel": "Corkscrew Crash", "Dragon": "Devastating Drake", "Electric": "Gigavolt Havoc", "Water": "Hydro Vortex", "Fire": "Inferno Overdrive", "Ghost": "Never-Ending Nightmare", "Bug": "Savage Spin-Out", "Psychic": "Shattered Psyche", "Ice": "Subzero Slammer", "Flying": "Supersonic Skystrike", "Ground": "Tectonic Rage", "Fairy": "Twinkle Tackle"}
	self.battle = battle
	self.dex = battle.dex
	if JS.truthy(JS.getp(JS.getp(self.dex.data, "Scripts"), "actions")):
		JS.assign(self, JS.getp(JS.getp(self.dex.data, "Scripts"), "actions"))
	if JS.truthy(JS.getp(battle.format, "actions")):
		JS.assign(self, JS.getp(battle.format, "actions"))

func runPursuitActivation(pokemon = null):
	if _dyn.has("runPursuitActivation"):
		return JS.call_fn(_dyn["runPursuitActivation"], self, [pokemon])
	if pokemon.skipPursuit:
		return null
	self.battle.runEvent("BeforeSwitchOut", pokemon)
	self.battle.clearActiveMove()
	if (JS.to_num(self.battle.gen) >= 5):
		self.battle.eachEvent("Update")
	if pokemon.pursuitActivated:
		self.battle.resolveFaints({"checkWin": (JS.to_num(self.battle.gen) >= 5)})
	if ((JS.truthy(pokemon.hp)) and (not (JS.truthy(pokemon.switchFlag)))):
		pokemon.pursuitActivated = false
		pokemon.skipPursuit = false
	else:
		pokemon.skipPursuit = true

func switchIn(pokemon = null, pos = null, sourceEffect = null, isDrag = null):
	if _dyn.has("switchIn"):
		return JS.call_fn(_dyn["switchIn"], self, [pokemon, pos, sourceEffect, isDrag])
	if sourceEffect == null:
		sourceEffect = JS.NULL
	if ((not (pokemon)) or (pokemon.isActive)):
		self.battle.hint("A switch failed because the Pokémon trying to switch in is already in.")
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
		if not (isDrag):
			self.runPursuitActivation(oldActive)
		if not (JS.truthy(self.battle.runEvent("SwitchOut", oldActive))):
			return false
		if not (JS.truthy(oldActive.hp)):
			if (JS.to_num(self.battle.gen) >= 5):
				self.battle.hint("A Pokemon can't switch between when it runs out of HP and when it faints")
				return false
			self.battle.hint("Previously chosen switches continue in Gen 2-4 after a Pursuit target faints.")
		else:
			self.battle.singleEvent("End", oldActive.getAbility(), oldActive.abilityState, oldActive)
			self.battle.singleEvent("End", oldActive.getItem(), oldActive.itemState, oldActive)
			self.battle.queue.cancelAction(oldActive)
			var newMove = JS.NULL
			if ((JS.seq(self.battle.gen, 4)) and (JS.truthy(sourceEffect))):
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
		oldActive.pursuitActivated = false
		oldActive.skipPursuit = false
		oldActive.position = pokemon.position
		if oldActive.fainted:
			oldActive.status = ""
		if (JS.to_num(self.battle.gen) <= 4):
			pokemon.lastItem = oldActive.lastItem
			oldActive.lastItem = ""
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
	if (JS.to_num(self.battle.gen) <= 4):
		if ((pokemon.itemKnockedOff) and (JS.truthy(pokemon.item))):
			self.battle.hint("In Gens 3-4, Knock Off makes a Pokémon lose its held item every time it switches in.")
			pokemon.item = ""
		if (JS.to_num(self.battle.gen) <= 2):
			var _it3 = self.battle.getAllActive()
			var _i4 = 0
			while _i4 < _it3.size():
				var poke = _it3[_i4]
				_i4 += 1
				poke.lastMove = JS.NULL
			if JS.seq(self.battle.gen, 1):
				pokemon.side.lastSelectedMoveSlot = 0
				var _it5 = pokemon.foes()
				var _i6 = 0
				while _i6 < _it5.size():
					var poke_2 = _it5[_i6]
					_i6 += 1
					if ((JS.truthy(JS.getp(poke_2.volatiles, "partialtrappinglock"))) and (JS.seq(JS.getp(JS.getp(poke_2.moveSlots, poke_2.side.lastSelectedMoveSlot), "id"), "metronome"))):
						poke_2.side.lastSelectedMove = "metronome"
						poke_2.side.lastEnemySelectedMove = "metronome"
						if JS.truthy(self.battle.queue.willMove(poke_2)):
							self.battle.queue.changeAction(poke_2, {"choice": "move", "poke": poke_2, "moveid": "metronome"})
	pokemon.abilityState = self.battle.initEffectState({"id": pokemon.ability, "target": pokemon})
	pokemon.itemState = self.battle.initEffectState({"id": pokemon.item, "target": pokemon})
	self.battle.runEvent("BeforeSwitchIn", pokemon)
	if JS.truthy(sourceEffect):
		self.battle.add(("drag" if isDrag else "switch"), pokemon, pokemon.getFullDetails, ("[from] " + JS.string(sourceEffect)))
	else:
		self.battle.add(("drag" if isDrag else "switch"), pokemon, pokemon.getFullDetails)
	pokemon.previouslySwitchedIn = JS.to_num(pokemon.previouslySwitchedIn) + 1
	if (JS.to_num(self.battle.gen) <= 4):
		self.battle.runEvent("EntryHazard", pokemon)
		if (((((JS.to_num(self.battle.gen) <= 2)) and (not (pokemon.side.faintedThisTurn)))) and (not (isDrag))):
			self.battle.runEvent("AfterSwitchInSelf", pokemon)
		if not (JS.truthy(pokemon.hp)):
			return false
		if ((JS.seq(self.battle.gen, 3)) and ((JS.to_num(self.battle.turn) > 0))):
			self.battle.runEvent("AfterEntryHazard", pokemon)
	if isDrag:
		self.runSwitch(pokemon)
	else:
		self.battle.queue.insertChoice({"choice": "runSwitch", "pokemon": pokemon})
	return (not not (JS.truthy(pokemon.hp)))

func dragIn(side = null, pos = null):
	if _dyn.has("dragIn"):
		return JS.call_fn(_dyn["dragIn"], self, [side, pos])
	var pokemon = self.battle.getRandomSwitchable(side)
	if ((not (pokemon)) or (pokemon.isActive)):
		return false
	var oldActive = JS.getp(side.active, pos)
	if not (oldActive):
		JS.throw_error(JS.error("nothing to drag out", "Error"))
		return null
	if not (JS.truthy(oldActive.hp)):
		return false
	if not (JS.truthy(self.battle.runEvent("DragOut", oldActive))):
		return false
	return self.switchIn(pokemon, pos, JS.NULL, true)

func runSwitch(pokemon = null):
	if _dyn.has("runSwitch"):
		return JS.call_fn(_dyn["runSwitch"], self, [pokemon])
	var switchersIn = [pokemon]
	while true:
		var _t1 = self.battle.queue.peek()
		if not (JS.seq((null if JS.nullish(_t1) else JS.getp(_t1, "choice")), "runSwitch")):
			break
		var nextSwitch = self.battle.queue.shift()
		switchersIn.append(JS.getp(nextSwitch, "pokemon"))
	var allActive = self.battle.getAllActive(true)
	self.battle.speedSort(allActive)
	var _f2 = func(a = null):
		return a.getFieldPositionValue()
	self.battle.speedOrder = JS.map(allActive, _f2)
	self.battle.fieldEvent("SwitchIn", switchersIn)
	var _it3 = switchersIn
	var _i4 = 0
	while _i4 < _it3.size():
		var poke = _it3[_i4]
		_i4 += 1
		if not (JS.truthy(poke.hp)):
			continue
		poke.isStarted = true
	if JS.seq(self.battle.gen, 4):
		var _it5 = self.battle.getAllActive()
		var _i6 = 0
		while _i6 < _it5.size():
			var poke_2 = _it5[_i6]
			_i6 += 1
			poke_2.removeVolatile("substitutebroken")
	return true

func runMove(moveOrMoveName = null, pokemon = null, targetLoc = null, options = null):
	if _dyn.has("runMove"):
		return JS.call_fn(_dyn["runMove"], self, [moveOrMoveName, pokemon, targetLoc, options])
	pokemon.activeMoveActions = JS.to_num(pokemon.activeMoveActions) + 1
	var zMove = (null if JS.nullish(options) else JS.getp(options, "zMove"))
	var maxMove = (null if JS.nullish(options) else JS.getp(options, "maxMove"))
	var externalMove = (null if JS.nullish(options) else JS.getp(options, "externalMove"))
	var originalTarget = (null if JS.nullish(options) else JS.getp(options, "originalTarget"))
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var _t1 = (maxMove if (maxMove) else zMove)
	var target = self.battle.getTarget(pokemon, (_t1 if (_t1) else moveOrMoveName), targetLoc, originalTarget)
	var baseMove = self.dex.getActiveMove(moveOrMoveName)
	var priority = JS.getp(baseMove, "priority")
	var pranksterBoosted = JS.getp(baseMove, "pranksterBoosted")
	if (((((((not JS.seq(JS.getp(baseMove, "id"), "struggle"))) and (not (zMove)))) and (not (maxMove)))) and (not (externalMove))):
		var changedMove = self.battle.runEvent("OverrideAction", pokemon, target, baseMove)
		if ((JS.truthy(changedMove)) and ((not JS.seq(changedMove, true)))):
			baseMove = self.dex.getActiveMove(changedMove)
			JS.setp(baseMove, "priority", priority)
			if pranksterBoosted:
				JS.setp(baseMove, "pranksterBoosted", pranksterBoosted)
			target = self.battle.getRandomTarget(pokemon, baseMove)
	var move = baseMove
	if zMove:
		move = self.getActiveZMove(baseMove, pokemon)
	elif maxMove:
		move = self.getActiveMaxMove(baseMove, pokemon)
	JS.setp(move, "isExternal", externalMove)
	self.battle.setActiveMove(move, pokemon, target)
	var willTryMove = self.battle.runEvent("BeforeMove", pokemon, target, move)
	if not (JS.truthy(willTryMove)):
		self.battle.runEvent("MoveAborted", pokemon, target, move)
		self.battle.clearActiveMove(true)
		pokemon.moveThisTurnResult = willTryMove
		return null
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "cantusetwice"))) and (JS.seq((null if JS.nullish(pokemon.lastMove) else JS.getp(pokemon.lastMove, "id")), JS.getp(move, "id")))):
		pokemon.addVolatile(JS.getp(move, "id"))
	if JS.truthy(JS.getp(move, "beforeMoveCallback")):
		if JS.call_fn(JS.getp(move, "beforeMoveCallback"), self.battle, [pokemon, target, move]):
			self.battle.clearActiveMove(true)
			pokemon.moveThisTurnResult = false
			return null
	pokemon.lastDamage = 0
	if not (externalMove):
		var lockedMove = pokemon.getLockedMove()
		if not (JS.truthy(lockedMove)):
			if ((not (JS.truthy(pokemon.deductPP(baseMove, JS.NULL, target)))) and ((not JS.seq(JS.getp(move, "id"), "struggle")))):
				self.battle.add("cant", pokemon, "nopp", move)
				self.battle.clearActiveMove(true)
				pokemon.moveThisTurnResult = false
				return null
		else:
			sourceEffect = self.dex.conditions.get_("lockedmove")
		pokemon.moveUsed(move, targetLoc)
	var noLock = ((not JS.truthy(JS.getp(pokemon.volatiles, "lockedmove"))) if (externalMove) else externalMove)
	if zMove:
		if pokemon.illusion:
			self.battle.singleEvent("End", self.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
		self.battle.add("-zpower", pokemon)
		pokemon.side.zMoveUsed = true
	var oldActiveMove = move
	var moveDidSomething = self.useMove(baseMove, pokemon, {"target": target, "sourceEffect": sourceEffect, "zMove": zMove, "maxMove": maxMove})
	self.battle.lastSuccessfulMoveThisTurn = ((JS.NULL if JS.nullish((null if JS.nullish(self.battle.activeMove) else JS.getp(self.battle.activeMove, "id"))) else (null if JS.nullish(self.battle.activeMove) else JS.getp(self.battle.activeMove, "id"))) if JS.truthy(moveDidSomething) else JS.NULL)
	if JS.truthy(self.battle.activeMove):
		move = self.battle.activeMove
	self.battle.singleEvent("AfterMove", move, JS.NULL, pokemon, target, move)
	self.battle.runEvent("AfterMove", pokemon, target, move)
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "cantusetwice"))) and (pokemon.removeVolatile(JS.getp(move, "id")))):
		self.battle.add("-hint", ("Some effects can force a Pokemon to use " + JS.getp(move, "name") + " again in a row."))
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "dance"))) and (JS.truthy(moveDidSomething)))) and (not (JS.getp(move, "isExternal")))):
		var dancers = []
		var _it2 = self.battle.getAllActive()
		var _i3 = 0
		while _i3 < _it2.size():
			var currentPoke = _it2[_i3]
			_i3 += 1
			if JS.seq(pokemon, currentPoke):
				continue
			if ((currentPoke.hasAbility("dancer")) and (not (JS.truthy(currentPoke.isSemiInvulnerable())))):
				dancers.append(currentPoke)
		var _f5 = func(a = null, b = null):
			var _t4 = (-((JS.to_num(JS.getp(b.storedStats, "spe")) - JS.to_num(JS.getp(a.storedStats, "spe")))))
			return (_t4 if JS.truthy(_t4) else (JS.getp(b.abilityState, "effectOrder") - JS.getp(a.abilityState, "effectOrder")))
		JS.sort(dancers, _f5)
		var targetOf1stDance = self.battle.activeTarget
		var _it6 = dancers
		var _i7 = 0
		while _i7 < _it6.size():
			var dancer = _it6[_i7]
			_i7 += 1
			if self.battle.resolveFaints():
				break
			if dancer.fainted:
				continue
			self.battle.add("-activate", dancer, "ability: Dancer")
			var dancersTarget = (targetOf1stDance if ((not (targetOf1stDance.isAlly(dancer))) and (pokemon.isAlly(dancer))) else pokemon)
			var dancersTargetLoc = dancer.getLocOf(dancersTarget)
			self.runMove(JS.getp(move, "id"), dancer, dancersTargetLoc, {"sourceEffect": self.dex.abilities.get_("dancer"), "externalMove": true})
	if ((noLock) and (JS.truthy(JS.getp(pokemon.volatiles, "lockedmove")))):
		JS.del(pokemon.volatiles, "lockedmove")
	if (JS.to_num(self.battle.gen) <= 4):
		var _it8 = self.battle.faintQueue
		var _i9 = 0
		while _i9 < _it8.size():
			var faintData = _it8[_i9]
			_i9 += 1
			if JS.getp(faintData, "faintEventDone"):
				continue
			JS.setp(faintData, "faintEventDone", true)
			self.battle.runEvent("Faint", JS.getp(faintData, "target"), JS.getp(faintData, "source"), JS.getp(faintData, "effect"))
	self.battle.resolveFaints()
	self.battle.checkWin()
	if (JS.to_num(self.battle.gen) <= 4):
		self.battle.activeMove = oldActiveMove

func useMove(move = null, pokemon = null, options = null):
	if _dyn.has("useMove"):
		return JS.call_fn(_dyn["useMove"], self, [move, pokemon, options])
	pokemon.moveThisTurnResult = null
	var oldMoveResult = pokemon.moveThisTurnResult
	var moveResult = self.useMoveInner(move, pokemon, options)
	if JS.seq(oldMoveResult, pokemon.moveThisTurnResult):
		pokemon.moveThisTurnResult = moveResult
	return moveResult

func useMoveInner(moveOrMoveName = null, pokemon = null, options = null):
	if _dyn.has("useMoveInner"):
		return JS.call_fn(_dyn["useMoveInner"], self, [moveOrMoveName, pokemon, options])
	var target = (null if JS.nullish(options) else JS.getp(options, "target"))
	var sourceEffect = (null if JS.nullish(options) else JS.getp(options, "sourceEffect"))
	var zMove = (null if JS.nullish(options) else JS.getp(options, "zMove"))
	var maxMove = (null if JS.nullish(options) else JS.getp(options, "maxMove"))
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(JS.getp(self.battle.effect, "id")))):
		sourceEffect = self.battle.effect
	if ((JS.truthy(sourceEffect)) and (JS.includes(["instruct", "custapberry"], JS.getp(sourceEffect, "id")))):
		sourceEffect = JS.NULL
	var move = self.dex.getActiveMove(moveOrMoveName)
	pokemon.lastMoveUsed = move
	if ((JS.seq(JS.getp(move, "id"), "weatherball")) and (zMove)):
		self.battle.singleEvent("ModifyType", move, JS.NULL, pokemon, target, move, move)
		if (not (JS.getp(move, "type") == "Normal")):
			sourceEffect = move
	if ((zMove) or ((((((not (JS.getp(move, "category") == "Status"))) and (JS.truthy(sourceEffect)))) and (JS.getp((sourceEffect), "isZ"))))):
		move = self.getActiveZMove(move, pokemon)
	if ((maxMove) and ((not (JS.getp(move, "category") == "Status")))):
		self.battle.singleEvent("ModifyType", move, JS.NULL, pokemon, target, move, move)
		self.battle.runEvent("ModifyType", pokemon, target, move, move)
	if ((maxMove) or ((((((not (JS.getp(move, "category") == "Status"))) and (JS.truthy(sourceEffect)))) and (JS.getp((sourceEffect), "isMax"))))):
		move = self.getActiveMaxMove(move, pokemon)
	if JS.truthy(self.battle.activeMove):
		JS.setp(move, "priority", JS.getp(self.battle.activeMove, "priority"))
		if not (JS.getp(move, "hasBounced")):
			JS.setp(move, "pranksterBoosted", JS.getp(self.battle.activeMove, "pranksterBoosted"))
	var baseTarget = JS.getp(move, "target")
	var targetRelayVar = {"target": target}
	targetRelayVar = self.battle.runEvent("ModifyTarget", pokemon, target, move, targetRelayVar, true)
	if (not (JS.getp(targetRelayVar, "target") == null)):
		target = JS.getp(targetRelayVar, "target")
	if (target == null):
		target = self.battle.getRandomTarget(pokemon, move)
	if (((JS.getp(move, "target") == "self")) or ((JS.getp(move, "target") == "allies"))):
		target = pokemon
	if JS.truthy(sourceEffect):
		JS.setp(move, "sourceEffect", JS.getp(sourceEffect, "id"))
		JS.setp(move, "ignoreAbility", JS.getp((sourceEffect), "ignoreAbility"))
	var moveResult = false
	self.battle.setActiveMove(move, pokemon, target)
	self.battle.singleEvent("ModifyType", move, JS.NULL, pokemon, target, move, move)
	self.battle.singleEvent("ModifyMove", move, JS.NULL, pokemon, target, move, move)
	if (not JS.seq(baseTarget, JS.getp(move, "target"))):
		target = self.battle.getRandomTarget(pokemon, move)
	move = self.battle.runEvent("ModifyType", pokemon, target, move, move)
	move = self.battle.runEvent("ModifyMove", pokemon, target, move, move)
	if (not JS.seq(baseTarget, JS.getp(move, "target"))):
		target = self.battle.getRandomTarget(pokemon, move)
	if ((not (JS.truthy(move))) or (pokemon.fainted)):
		return false
	var attrs = ""
	var movename = JS.getp(move, "name")
	if JS.seq(JS.getp(move, "id"), "hiddenpower"):
		movename = "Hidden Power"
	if JS.truthy(sourceEffect):
		attrs = attrs + ("|[from] " + JS.getp(sourceEffect, "fullname"))
	if ((zMove) and (JS.seq(JS.getp(move, "isZ"), true))):
		attrs = ("|[anim]" + movename + attrs)
		movename = ("Z-" + movename)
	self.battle.addMove("move", pokemon, movename, (JS.string(target) + attrs))
	if zMove:
		self.runZPower(move, pokemon)
	if not (target):
		self.battle.attrLastMove("[notarget]")
		self.battle.add(("-fail" if (JS.to_num(self.battle.gen) >= 5) else "-notarget"), pokemon)
		return false
	var _t1 = pokemon.getMoveTargets(move, target)
	var targets = JS.getp(_t1, "targets")
	var pressureTargets = JS.getp(_t1, "pressureTargets")
	if JS.truthy(targets.size()):
		target = JS.getp(targets, (targets.size() - 1))
	var callerMoveForPressure = (sourceEffect if ((JS.truthy(sourceEffect)) and (JS.truthy(JS.getp((sourceEffect), "pp")))) else JS.NULL)
	if ((not (JS.truthy(sourceEffect))) or (JS.truthy(callerMoveForPressure))):
		var extraPP = 0
		var _it2 = pressureTargets
		var _i3 = 0
		while _i3 < _it2.size():
			var source = _it2[_i3]
			_i3 += 1
			var ppDrop = self.battle.runEvent("DeductPP", source, pokemon, move)
			if (not JS.seq(ppDrop, true)):
				extraPP = JS.add(extraPP, (ppDrop if JS.truthy(ppDrop) else 0))
		if (extraPP > 0):
			pokemon.deductPP((callerMoveForPressure if JS.truthy(callerMoveForPressure) else moveOrMoveName), extraPP)
	var tryMoveResult = self.battle.singleEvent("TryMove", move, JS.NULL, pokemon, target, move)
	if JS.truthy(tryMoveResult):
		tryMoveResult = self.battle.runEvent("TryMove", pokemon, target, move)
	if not (JS.truthy(tryMoveResult)):
		return tryMoveResult
	self.battle.singleEvent("UseMoveMessage", move, JS.NULL, pokemon, target, move)
	if (JS.getp(move, "ignoreImmunity") == null):
		JS.setp(move, "ignoreImmunity", ((JS.getp(move, "category") == "Status")))
	if (((not JS.seq(self.battle.gen, 4))) and (JS.seq(JS.getp(move, "selfdestruct"), "always"))):
		self.battle.faint(pokemon, pokemon, move)
	var damage = false
	if (((((((JS.getp(move, "target") == "all")) or ((JS.getp(move, "target") == "foeSide")))) or ((JS.getp(move, "target") == "allySide")))) or ((JS.getp(move, "target") == "allyTeam"))):
		damage = self.tryMoveHit(targets, pokemon, move)
		if JS.seq(damage, self.battle.NOT_FAIL):
			pokemon.moveThisTurnResult = JS.NULL
		if ((((JS.truthy(damage)) or (JS.seq(damage, 0)))) or ((damage == null))):
			moveResult = true
	else:
		if not (JS.truthy(targets.size())):
			self.battle.attrLastMove("[notarget]")
			self.battle.add(("-fail" if (JS.to_num(self.battle.gen) >= 5) else "-notarget"), pokemon)
			return false
		if ((JS.seq(self.battle.gen, 4)) and (JS.seq(JS.getp(move, "selfdestruct"), "always"))):
			self.battle.faint(pokemon, pokemon, move)
		moveResult = self.trySpreadMoveHit(targets, pokemon, move)
	if ((JS.truthy(JS.getp(move, "selfBoost"))) and (moveResult)):
		self.moveHit(pokemon, pokemon, move, JS.getp(move, "selfBoost"), false, true)
	if not (JS.truthy(pokemon.hp)):
		self.battle.faint(pokemon, pokemon, move)
	if not (moveResult):
		var originalHp = pokemon.hp
		self.battle.singleEvent("MoveFail", move, JS.NULL, target, pokemon, move)
		if ((((pokemon) and ((not JS.seq(pokemon, target))))) and ((not (JS.getp(move, "category") == "Status")))):
			self.battle.runEvent("EmergencyExit", pokemon, pokemon, null, originalHp)
		return false
	if (JS.to_num(self.battle.gen) <= 4):
		self.battle.resolveFaints({"checkWin": false})
	if ((not (self.battle.suppressingSecondaries())) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))):
		var originalHp_2 = pokemon.hp
		self.battle.singleEvent("AfterMoveSecondarySelf", move, JS.NULL, pokemon, target, move)
		self.battle.runEvent("AfterMoveSecondarySelf", pokemon, target, move)
		if ((((pokemon) and ((not JS.seq(pokemon, target))))) and ((not (JS.getp(move, "category") == "Status")))):
			self.battle.runEvent("EmergencyExit", pokemon, pokemon, null, originalHp_2)
	return true

func trySpreadMoveHit(targets = null, pokemon = null, move = null, notActive = null):
	if _dyn.has("trySpreadMoveHit"):
		return JS.call_fn(_dyn["trySpreadMoveHit"], self, [targets, pokemon, move, notActive])
	if (((targets.size() > 1)) and (not (JS.getp(move, "smartTarget")))):
		JS.setp(move, "spreadHit", true)
	var moveSteps = [Callable(self, "hitStepInvulnerabilityEvent"), Callable(self, "hitStepTryHitEvent"), Callable(self, "hitStepTypeImmunity"), Callable(self, "hitStepTryImmunity"), Callable(self, "hitStepAccuracy"), Callable(self, "hitStepBreakProtect"), Callable(self, "hitStepStealBoosts"), Callable(self, "hitStepMoveHitLoop")]
	if (JS.to_num(self.battle.gen) <= 6):
		var _t1 = [JS.getp(moveSteps, 2), JS.getp(moveSteps, 1)]
		JS.setp(moveSteps, 1, JS.getp(_t1, 0))
		JS.setp(moveSteps, 2, JS.getp(_t1, 1))
	if JS.seq(self.battle.gen, 4):
		var _t2 = [JS.getp(moveSteps, 4), JS.getp(moveSteps, 2)]
		JS.setp(moveSteps, 2, JS.getp(_t2, 0))
		JS.setp(moveSteps, 4, JS.getp(_t2, 1))
	if notActive:
		self.battle.setActiveMove(move, pokemon, JS.getp(targets, 0))
	var _t3 = self.battle.singleEvent("Try", move, JS.NULL, pokemon, JS.getp(targets, 0), move)
	var _t4 = (self.battle.singleEvent("PrepareHit", move, {}, JS.getp(targets, 0), pokemon, move) if JS.truthy(_t3) else _t3)
	var hitResult = (self.battle.runEvent("PrepareHit", pokemon, JS.getp(targets, 0), move) if JS.truthy(_t4) else _t4)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			self.battle.add("-fail", pokemon)
			self.battle.attrLastMove("[still]")
		return JS.seq(hitResult, self.battle.NOT_FAIL)
	var atLeastOneFailure = false
	var _it5 = moveSteps
	var _i6 = 0
	while _i6 < _it5.size():
		var step = _it5[_i6]
		_i6 += 1
		var hitResults = JS.call_fn(step, self, [targets, pokemon, move])
		if not (JS.truthy(hitResults)):
			continue
		var _f7 = func(val = null, i = null):
			return (JS.getp(hitResults, i) if JS.truthy(JS.getp(hitResults, i)) else JS.seq(JS.getp(hitResults, i), 0))
		targets = JS.filter(targets, _f7)
		var _f8 = func(val_2 = null):
			return JS.seq(val_2, false)
		atLeastOneFailure = ((atLeastOneFailure) or (JS.some(hitResults, _f8)))
		if ((JS.getp(move, "smartTarget")) and (atLeastOneFailure)):
			JS.setp(move, "smartTarget", false)
		if not (JS.truthy(targets.size())):
			break
	JS.setp(move, "hitTargets", targets)
	var moveResult = (not not (JS.truthy(targets.size())))
	if ((not (moveResult)) and (not (atLeastOneFailure))):
		pokemon.moveThisTurnResult = JS.NULL
	var _f9 = func(p = null):
		return p.getSlot()
	var hitSlot = JS.map(targets, _f9)
	if JS.getp(move, "spreadHit"):
		self.battle.attrLastMove(("[spread] " + JS.join(hitSlot, ",")))
	return moveResult

func hitStepInvulnerabilityEvent(targets = null, pokemon = null, move = null):
	if _dyn.has("hitStepInvulnerabilityEvent"):
		return JS.call_fn(_dyn["hitStepInvulnerabilityEvent"], self, [targets, pokemon, move])
	if JS.seq(JS.getp(move, "id"), "helpinghand"):
		return JS.fill(JS.new_array([targets.size()]), true)
	var hitResults = []
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		if JS.truthy(JS.getp(target.volatiles, "commanding")):
			JS.setp(hitResults, i, false)
		elif (((((JS.to_num(self.battle.gen) >= 8)) and (JS.seq(JS.getp(move, "id"), "toxic")))) and (pokemon.hasType("Poison"))):
			JS.setp(hitResults, i, true)
		else:
			JS.setp(hitResults, i, self.battle.runEvent("Invulnerability", target, pokemon, move))
		if JS.seq(JS.getp(hitResults, i), false):
			if JS.getp(move, "smartTarget"):
				JS.setp(move, "smartTarget", false)
			else:
				if not (JS.getp(move, "spreadHit")):
					self.battle.attrLastMove("[miss]")
				self.battle.add("-miss", pokemon, target)
	return hitResults

func hitStepTryHitEvent(targets = null, pokemon = null, move = null):
	if _dyn.has("hitStepTryHitEvent"):
		return JS.call_fn(_dyn["hitStepTryHitEvent"], self, [targets, pokemon, move])
	var hitResults = self.battle.runEvent("TryHit", targets, pokemon, move)
	if ((not (JS.truthy(JS.call_method(hitResults, "includes", [true])))) and (JS.truthy(JS.call_method(hitResults, "includes", [false])))):
		self.battle.add("-fail", pokemon)
		self.battle.attrLastMove("[still]")
	var _it1 = JS.iter(range(targets.size()))
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		if (not JS.seq(JS.getp(hitResults, i), self.battle.NOT_FAIL)):
			JS.setp(hitResults, i, (JS.getp(hitResults, i) if JS.truthy(JS.getp(hitResults, i)) else false))
	return hitResults

func hitStepTypeImmunity(targets = null, pokemon = null, move = null):
	if _dyn.has("hitStepTypeImmunity"):
		return JS.call_fn(_dyn["hitStepTypeImmunity"], self, [targets, pokemon, move])
	if (JS.getp(move, "ignoreImmunity") == null):
		JS.setp(move, "ignoreImmunity", ((JS.getp(move, "category") == "Status")))
	var hitResults = []
	var _it1 = JS.iter(range(targets.size()))
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		JS.setp(hitResults, i, JS.getp(targets, i).runImmunity(move, (not JS.getp(move, "smartTarget"))))
	return hitResults

func hitStepTryImmunity(targets = null, pokemon = null, move = null):
	if _dyn.has("hitStepTryImmunity"):
		return JS.call_fn(_dyn["hitStepTryImmunity"], self, [targets, pokemon, move])
	var hitResults = []
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		if (((((((JS.to_num(self.battle.gen) >= 6)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "powder"))))) and ((not JS.seq(target, pokemon))))) and (not (self.dex.getImmunity("powder", target)))):
			self.battle.debug("natural powder immunity")
			self.battle.add("-immune", target)
			JS.setp(hitResults, i, false)
		elif not (JS.truthy(self.battle.singleEvent("TryImmunity", move, {}, target, pokemon, move))):
			self.battle.add("-immune", target)
			JS.setp(hitResults, i, false)
		elif (((((((((JS.to_num(self.battle.gen) >= 7)) and (JS.getp(move, "pranksterBoosted")))) and (pokemon.hasAbility("prankster")))) and (not (JS.getp(targets, i).isAlly(pokemon))))) and (not (self.dex.getImmunity("prankster", target)))):
			self.battle.debug("natural prankster immunity")
			if ((target.illusion) or (not (((JS.truthy(JS.getp(move, "status"))) and (not (self.dex.getImmunity(JS.getp(move, "status"), target))))))):
				self.battle.hint("Since gen 7, Dark is immune to Prankster moves.")
			self.battle.add("-immune", target)
			JS.setp(hitResults, i, false)
		else:
			JS.setp(hitResults, i, true)
	return hitResults

func hitStepAccuracy(targets = null, pokemon = null, move = null):
	if _dyn.has("hitStepAccuracy"):
		return JS.call_fn(_dyn["hitStepAccuracy"], self, [targets, pokemon, move])
	var hitResults = []
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		self.battle.activeTarget = target
		var accuracy = JS.getp(move, "accuracy")
		if JS.getp(move, "ohko"):
			if not (JS.truthy(target.isSemiInvulnerable())):
				accuracy = 30
				if ((((JS.seq(JS.getp(move, "ohko"), "Ice")) and ((JS.to_num(self.battle.gen) >= 7)))) and (not (pokemon.hasType("Ice")))):
					accuracy = 20
				if ((((not (JS.truthy(JS.getp(target.volatiles, "dynamax")))) and ((JS.to_num(pokemon.level) >= JS.to_num(target.level))))) and (((JS.seq(JS.getp(move, "ohko"), true)) or (not (target.hasType(JS.getp(move, "ohko"))))))):
					accuracy = accuracy + ((pokemon.level - target.level))
				else:
					self.battle.add("-immune", target, "[ohko]")
					JS.setp(hitResults, i, false)
					continue
		else:
			accuracy = self.battle.runEvent("ModifyAccuracy", target, pokemon, move, accuracy)
			if (not JS.seq(accuracy, true)):
				var boost = 0
				if not (JS.getp(move, "ignoreAccuracy")):
					var boosts = self.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
					boost = JS.call_fn(self.battle.clampIntRange, self.battle, [JS.getp(boosts, "accuracy"), -6, 6])
				if not (JS.getp(move, "ignoreEvasion")):
					var boosts_2 = self.battle.runEvent("ModifyBoost", target, JS.NULL, JS.NULL, JS.merge([target.boosts]))
					boost = JS.call_fn(self.battle.clampIntRange, self.battle, [(boost - JS.to_num(JS.getp(boosts_2, "evasion"))), -6, 6])
				if (boost > 0):
					accuracy = JS.call_fn(self.battle.trunc, self.battle, [JS.div((accuracy * ((3 + boost))), 3)])
				elif (boost < 0):
					accuracy = JS.call_fn(self.battle.trunc, self.battle, [JS.div((accuracy * 3), ((3 - boost)))])
		if ((((JS.getp(move, "alwaysHit")) or (((((JS.seq(JS.getp(move, "id"), "toxic")) and ((JS.to_num(self.battle.gen) >= 8)))) and (pokemon.hasType("Poison")))))) or ((((((JS.getp(move, "target") == "self")) and ((JS.getp(move, "category") == "Status")))) and (not (JS.truthy(target.isSemiInvulnerable())))))):
			accuracy = true
		else:
			accuracy = self.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
		if (((not JS.seq(accuracy, true))) and (not (self.battle.randomChance(accuracy, 100)))):
			if JS.getp(move, "smartTarget"):
				JS.setp(move, "smartTarget", false)
			else:
				if not (JS.getp(move, "spreadHit")):
					self.battle.attrLastMove("[miss]")
				self.battle.add("-miss", pokemon, target)
			if ((((not (JS.getp(move, "ohko"))) and (pokemon.hasItem("blunderpolicy")))) and (pokemon.useItem())):
				self.battle.boost({"spe": 2}, pokemon)
			JS.setp(hitResults, i, false)
			continue
		JS.setp(hitResults, i, true)
	return hitResults

func hitStepBreakProtect(targets = null, pokemon = null, move = null):
	if _dyn.has("hitStepBreakProtect"):
		return JS.call_fn(_dyn["hitStepBreakProtect"], self, [targets, pokemon, move])
	if JS.getp(move, "breaksProtect"):
		var _it1 = targets
		var _i2 = 0
		while _i2 < _it1.size():
			var target = _it1[_i2]
			_i2 += 1
			var broke = false
			var _it3 = ["banefulbunker", "burningbulwark", "kingsshield", "obstruct", "protect", "silktrap", "spikyshield"]
			var _i4 = 0
			while _i4 < _it3.size():
				var effectid = _it3[_i4]
				_i4 += 1
				if target.removeVolatile(effectid):
					broke = true
			if (((JS.to_num(self.battle.gen) >= 6)) or (not (target.isAlly(pokemon)))):
				var _it5 = ["craftyshield", "matblock", "quickguard", "wideguard"]
				var _i6 = 0
				while _i6 < _it5.size():
					var effectid_2 = _it5[_i6]
					_i6 += 1
					if target.side.removeSideCondition(effectid_2):
						broke = true
			if broke:
				if JS.seq(JS.getp(move, "id"), "feint"):
					self.battle.add("-activate", target, "move: Feint")
				else:
					self.battle.add("-activate", target, ("move: " + JS.getp(move, "name")), "[broken]")
				if (JS.to_num(self.battle.gen) >= 6):
					JS.del(target.volatiles, "stall")
	return null

func hitStepStealBoosts(targets = null, pokemon = null, move = null):
	if _dyn.has("hitStepStealBoosts"):
		return JS.call_fn(_dyn["hitStepStealBoosts"], self, [targets, pokemon, move])
	var target = JS.getp(targets, 0)
	if JS.getp(move, "stealsBoosts"):
		var boosts = {}
		var stolen = false
		var statName = null
		for _k1 in JS.keys(target.boosts):
			statName = _k1
			var stage = JS.getp(target.boosts, statName)
			if (stage > 0):
				JS.setp(boosts, statName, stage)
				stolen = true
		if stolen:
			self.battle.attrLastMove("[still]")
			self.battle.add("-clearpositiveboost", target, pokemon, ("move: " + JS.getp(move, "name")))
			self.battle.boost(boosts, pokemon, pokemon)
			var statName2 = null
			for _k2 in JS.keys(boosts):
				statName2 = _k2
				JS.setp(boosts, statName2, 0)
			target.setBoost(boosts)
			if JS.seq(JS.getp(move, "id"), "spectralthief"):
				self.battle.addMove("-anim", pokemon, "Spectral Thief", target)
	return null

func afterMoveSecondaryEvent(targets = null, pokemon = null, move = null):
	if _dyn.has("afterMoveSecondaryEvent"):
		return JS.call_fn(_dyn["afterMoveSecondaryEvent"], self, [targets, pokemon, move])
	self.battle.singleEvent("AfterMoveSecondary", move, JS.NULL, JS.getp(targets, 0), pokemon, move)
	self.battle.runEvent("AfterMoveSecondary", targets, pokemon, move)
	return null

func tryMoveHit(targetOrTargets = null, pokemon = null, move = null):
	if _dyn.has("tryMoveHit"):
		return JS.call_fn(_dyn["tryMoveHit"], self, [targetOrTargets, pokemon, move])
	var target = (JS.getp(targetOrTargets, 0) if (targetOrTargets is Array) else targetOrTargets)
	var targets = (targetOrTargets if (targetOrTargets is Array) else [target])
	self.battle.setActiveMove(move, pokemon, JS.getp(targets, 0))
	var _t1 = self.battle.singleEvent("Try", move, JS.NULL, pokemon, target, move)
	var _t2 = (self.battle.singleEvent("PrepareHit", move, {}, target, pokemon, move) if JS.truthy(_t1) else _t1)
	var hitResult = (self.battle.runEvent("PrepareHit", pokemon, target, move) if JS.truthy(_t2) else _t2)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			self.battle.add("-fail", pokemon)
			self.battle.attrLastMove("[still]")
		return false
	var isFFAHazard = (((JS.getp(move, "target") == "foeSide")) and ((self.battle.gameType == "freeforall")))
	if (JS.getp(move, "target") == "all"):
		hitResult = self.battle.runEvent("TryHitField", target, pokemon, move)
	elif isFFAHazard:
		var hitResults = self.battle.runEvent("TryHitSide", targets, pokemon, move)
		var _f3 = func(result = null):
			return (not JS.truthy(result))
		if JS.some(hitResults, _f3):
			return false
		hitResult = true
	else:
		hitResult = self.battle.runEvent("TryHitSide", target, pokemon, move)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			self.battle.add("-fail", pokemon)
			self.battle.attrLastMove("[still]")
		return false
	return self.moveHit((targets if isFFAHazard else target), pokemon, move)

func hitStepMoveHitLoop(targets = null, pokemon = null, move = null):
	if _dyn.has("hitStepMoveHitLoop"):
		return JS.call_fn(_dyn["hitStepMoveHitLoop"], self, [targets, pokemon, move])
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
			if (JS.to_num(self.battle.gen) >= 5):
				targetHits = self.battle.sample([2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 5, 5, 5])
				if (((targetHits < 4)) and (pokemon.hasItem("loadeddice"))):
					targetHits = (5 - self.battle.random(2))
			else:
				targetHits = self.battle.sample([2, 2, 2, 3, 3, 3, 4, 5])
		else:
			targetHits = self.battle.random(JS.getp(targetHits, 0), JS.add(JS.getp(targetHits, 1), 1))
	if ((JS.seq(targetHits, 10)) and (pokemon.hasItem("loadeddice"))):
		targetHits = targetHits - self.battle.random(7)
	targetHits = JS.floor_(targetHits)
	var nullDamage = true
	var moveDamage = []
	var isSleepUsable = (JS.getp(move, "sleepUsable") if (JS.getp(move, "sleepUsable")) else JS.getp(self.dex.moves.get_(JS.getp(move, "sourceEffect")), "sleepUsable"))
	var targetsCopy = [JS.arr_slice(targets, 0)]
	var hit = null
	hit = 1
	while (hit <= targetHits):
		if JS.includes(damage, false):
			break
		if (((((hit > 1)) and (JS.seq(pokemon.status, "slp")))) and (((not (isSleepUsable)) or (JS.seq(self.battle.gen, 4))))):
			break
		var _f3 = func(target = null):
			return (not JS.truthy((null if JS.nullish(target) else target.hp)))
		if JS.every(targets, _f3):
			break
		JS.setp(move, "hit", hit)
		JS.setp(move, "lastHit", JS.seq(JS.getp(move, "hit"), targetHits))
		if ((JS.getp(move, "smartTarget")) and ((targets.size() > 1))):
			targetsCopy[0] = [JS.getp(targets, (hit - 1))]
			damage = [JS.getp(damage, (hit - 1))]
		else:
			targetsCopy[0] = JS.arr_slice(targets, 0)
		var target_2 = JS.getp(targetsCopy[0], 0)
		if ((target_2) and ((JS.type_of(JS.getp(move, "smartTarget")) == "boolean"))):
			if (hit > 1):
				self.battle.addMove("-anim", pokemon, JS.getp(move, "name"), target_2)
			else:
				self.battle.retargetLastMove(target_2)
		if ((((target_2) and (JS.getp(move, "multiaccuracy")))) and ((hit > 1))):
			var accuracy = JS.getp(move, "accuracy")
			var boostTable = [1, JS.div(4, 3), JS.div(5, 3), 2, JS.div(7, 3), JS.div(8, 3), 3]
			if (not JS.seq(accuracy, true)):
				if not (JS.getp(move, "ignoreAccuracy")):
					var boosts = self.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
					var boost = JS.call_fn(self.battle.clampIntRange, self.battle, [JS.getp(boosts, "accuracy"), -6, 6])
					if (boost > 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, boost))
					else:
						accuracy = JS.div(accuracy, JS.getp(boostTable, (-boost)))
				if not (JS.getp(move, "ignoreEvasion")):
					var boosts_2 = self.battle.runEvent("ModifyBoost", target_2, JS.NULL, JS.NULL, JS.merge([target_2.boosts]))
					var boost_2 = JS.call_fn(self.battle.clampIntRange, self.battle, [JS.getp(boosts_2, "evasion"), -6, 6])
					if (boost_2 > 0):
						accuracy = JS.div(accuracy, JS.getp(boostTable, boost_2))
					elif (boost_2 < 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, (-boost_2)))
			accuracy = self.battle.runEvent("ModifyAccuracy", target_2, pokemon, move, accuracy)
			if not (JS.getp(move, "alwaysHit")):
				accuracy = self.battle.runEvent("Accuracy", target_2, pokemon, move, accuracy)
				if (((not JS.seq(accuracy, true))) and (not (self.battle.randomChance(accuracy, 100)))):
					break
		var moveData = move
		if not (JS.truthy(JS.getp(moveData, "flags"))):
			JS.setp(moveData, "flags", {})
		var moveDamageThisHit = null
		var _t4 = self.spreadMoveHit(targetsCopy[0], pokemon, move, moveData)
		moveDamageThisHit = JS.getp(_t4, 0)
		targetsCopy[0] = JS.getp(_t4, 1)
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
		self.battle.eachEvent("Update")
		if ((not (JS.truthy(pokemon.hp))) and (JS.seq(targets.size(), 1))):
			hit = hit + 1
			break
		hit = hit + 1
	if JS.seq(hit, 1):
		return JS.fill(damage, false)
	if nullDamage:
		JS.fill(damage, false)
	if (JS.to_num(self.battle.gen) >= 5):
		self.battle.resolveFaints({"checkWin": (not JS.truthy(pokemon.hp))})
	if ((JS.truthy(JS.getp(move, "multihit"))) and ((not (JS.type_of(JS.getp(move, "smartTarget")) == "boolean")))):
		self.battle.add("-hitcount", JS.getp(targets, 0), (hit - 1))
	var _f9 = func(val_2 = null, i_3 = null):
		return ((JS.seq(val_2, 0)) and (not (not (JS.getp(targetsCopy[0], i_3)))))
	if ((JS.truthy(JS.getp(move, "totalDamage"))) or (((JS.getp(move, "struggleRecoil")) and (JS.some(damage, _f9))))):
		self.applyRecoilDamage(JS.getp(move, "totalDamage"), move, pokemon)
	if JS.getp(move, "smartTarget"):
		targetsCopy[0] = JS.arr_slice(targets, 0)
	var _it10 = JS.iter(JS.entries_of(targetsCopy[0]))
	var _i11 = 0
	while _i11 < _it10.size():
		var _t12 = _it10[_i11]
		var i_4 = JS.getp(_t12, 0)
		var target_3 = JS.getp(_t12, 1)
		_i11 += 1
		if ((target_3) and ((not JS.seq(pokemon, target_3)))):
			target_3.gotAttacked(move, JS.getp(moveDamage, i_4), pokemon)
			if (JS.type_of(JS.getp(moveDamage, i_4)) == "number"):
				target_3.timesAttacked = target_3.timesAttacked + (1 if JS.getp(move, "smartTarget") else (hit - 1))
	if ((JS.getp(move, "ohko")) and (not (JS.truthy(JS.getp(targets, 0).hp)))):
		self.battle.add("-ohko")
	var _f13 = func(val_3 = null):
		return ((not (not (JS.truthy(val_3)))) or (JS.seq(val_3, 0)))
	if not (JS.some(damage, _f13)):
		return damage
	self.battle.eachEvent("Update")
	if not (self.battle.suppressingSecondaries()):
		var _f14 = func(val_4 = null):
			return (not not (val_4))
		self.afterMoveSecondaryEvent(JS.filter(targetsCopy[0], _f14), pokemon, move)
		var _it15 = JS.iter(JS.entries_of(damage))
		var _i16 = 0
		while _i16 < _it15.size():
			var _t17 = _it15[_i16]
			var i_5 = JS.getp(_t17, 0)
			var d = JS.getp(_t17, 1)
			_i16 += 1
			var curDamage = (JS.getp(move, "totalDamage") if JS.seq(targets.size(), 1) else d)
			if (((JS.type_of(curDamage) == "number")) and (JS.truthy(JS.getp(targets, i_5).hp))):
				var targetHPBeforeDamage = (((JS.getp(targets, i_5).hurtThisTurn if JS.truthy(JS.getp(targets, i_5).hurtThisTurn) else 0)) + curDamage)
				self.battle.runEvent("EmergencyExit", JS.getp(targets, i_5), pokemon, null, targetHPBeforeDamage)
	return damage

func spreadMoveHit(targets = null, pokemon = null, moveOrMoveName = null, hitEffect = null, isSecondary = null, isSelf = null):
	if _dyn.has("spreadMoveHit"):
		return JS.call_fn(_dyn["spreadMoveHit"], self, [targets, pokemon, moveOrMoveName, hitEffect, isSecondary, isSelf])
	var target = JS.getp(targets, 0)
	var damage = []
	var _it1 = JS.iter(range(targets.size()))
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		JS.setp(damage, i, true)
	var move = self.dex.getActiveMove(moveOrMoveName)
	var hitResult = true
	var moveData = hitEffect
	if not (JS.truthy(moveData)):
		moveData = move
	if not (JS.truthy(JS.getp(moveData, "flags"))):
		JS.setp(moveData, "flags", {})
	if (((JS.getp(move, "target") == "all")) and (not (isSelf))):
		hitResult = self.battle.singleEvent("TryHitField", moveData, {}, (target if (target) else JS.NULL), pokemon, move)
	elif (((((((JS.getp(move, "target") == "foeSide")) or ((JS.getp(move, "target") == "allySide")))) or ((JS.getp(move, "target") == "allyTeam")))) and (not (isSelf))):
		hitResult = self.battle.singleEvent("TryHitSide", moveData, {}, (target if (target) else JS.NULL), pokemon, move)
	elif target:
		hitResult = self.battle.singleEvent("TryHit", moveData, {}, target, pokemon, move)
	if not (JS.truthy(hitResult)):
		if JS.seq(hitResult, false):
			self.battle.add("-fail", pokemon)
			self.battle.attrLastMove("[still]")
		return [[false], targets]
	if ((not (isSecondary)) and (not (isSelf))):
		if (((((((not (JS.getp(move, "target") == "all"))) and ((not (JS.getp(move, "target") == "allyTeam"))))) and ((not (JS.getp(move, "target") == "allySide"))))) and ((not (JS.getp(move, "target") == "foeSide")))):
			damage = self.tryPrimaryHitEvent(damage, targets, pokemon, move, moveData, isSecondary)
	var _it3 = JS.iter(range(targets.size()))
	var _i4 = 0
	while _i4 < _it3.size():
		var i_2 = _it3[_i4]
		_i4 += 1
		if JS.seq(JS.getp(damage, i_2), self.battle.HIT_SUBSTITUTE):
			JS.setp(damage, i_2, true)
			JS.setp(targets, i_2, JS.NULL)
		if ((((JS.getp(targets, i_2)) and (isSecondary))) and (not (JS.truthy(JS.getp(moveData, "self"))))):
			JS.setp(damage, i_2, true)
		if not (JS.truthy(JS.getp(damage, i_2))):
			JS.setp(targets, i_2, false)
	damage = self.getSpreadDamage(damage, targets, pokemon, move, moveData, isSecondary, isSelf)
	var _it5 = JS.iter(range(targets.size()))
	var _i6 = 0
	while _i6 < _it5.size():
		var i_3 = _it5[_i6]
		_i6 += 1
		if JS.seq(JS.getp(damage, i_3), false):
			JS.setp(targets, i_3, false)
	damage = self.battle.spreadDamage(damage, targets, pokemon, move)
	var _it7 = JS.iter(range(targets.size()))
	var _i8 = 0
	while _i8 < _it7.size():
		var i_4 = _it7[_i8]
		_i8 += 1
		if JS.seq(JS.getp(damage, i_4), false):
			JS.setp(targets, i_4, false)
	damage = self.runMoveEffects(damage, targets, pokemon, move, moveData, isSecondary, isSelf)
	var _it9 = JS.iter(range(targets.size()))
	var _i10 = 0
	while _i10 < _it9.size():
		var i_5 = _it9[_i10]
		_i10 += 1
		if ((not (JS.truthy(JS.getp(damage, i_5)))) and ((not JS.seq(JS.getp(damage, i_5), 0)))):
			JS.setp(targets, i_5, false)
	var activeTarget = self.battle.activeTarget
	if ((JS.truthy(JS.getp(moveData, "self"))) and (not (JS.getp(move, "selfDropped")))):
		self.selfDrops(targets, pokemon, move, moveData, isSecondary)
	if JS.truthy(JS.getp(moveData, "secondaries")):
		self.secondaries(targets, pokemon, move, moveData, isSelf)
	self.battle.activeTarget = activeTarget
	if JS.getp(moveData, "forceSwitch"):
		damage = self.forceSwitch(damage, targets, pokemon, move)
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
		if (JS.to_num(self.battle.gen) >= 5):
			self.battle.runEvent("DamagingHit", damagedTargets, pokemon, move, damagedDamage)
		if ((JS.truthy(JS.getp(moveData, "onAfterHit"))) and (JS.truthy(pokemon.hp))):
			var _it16 = damagedTargets
			var _i17 = 0
			while _i17 < _it16.size():
				var t_2 = _it16[_i17]
				_i17 += 1
				self.battle.singleEvent("AfterHit", moveData, {}, t_2, pokemon, move)
		if (JS.to_num(self.battle.gen) < 5):
			self.battle.runEvent("DamagingHit", damagedTargets, pokemon, move, damagedDamage)
		self.battle.runEvent("EmergencyExit", pokemon, null, null, pokemonOriginalHP)
	return [damage, targets]

func tryPrimaryHitEvent(damage = null, targets = null, pokemon = null, move = null, moveData = null, isSecondary = null):
	if _dyn.has("tryPrimaryHitEvent"):
		return JS.call_fn(_dyn["tryPrimaryHitEvent"], self, [damage, targets, pokemon, move, moveData, isSecondary])
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		if not (target):
			continue
		JS.setp(damage, i, self.battle.runEvent("TryPrimaryHit", target, pokemon, moveData))
	return damage

func getSpreadDamage(damage = null, targets = null, source = null, move = null, moveData = null, isSecondary = null, isSelf = null):
	if _dyn.has("getSpreadDamage"):
		return JS.call_fn(_dyn["getSpreadDamage"], self, [damage, targets, source, move, moveData, isSecondary, isSelf])
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		if not (target):
			continue
		self.battle.activeTarget = target
		JS.setp(damage, i, null)
		var curDamage = self.getDamage(source, target, moveData)
		if ((JS.seq(curDamage, false)) or (JS.is_null(curDamage))):
			if ((((JS.seq(JS.getp(damage, i), false)) and (not (isSecondary)))) and (not (isSelf))):
				self.battle.add("-fail", source)
				self.battle.attrLastMove("[still]")
			self.battle.debug("damage calculation interrupted")
			JS.setp(damage, i, false)
			continue
		JS.setp(damage, i, curDamage)
	return damage

func runMoveEffects(damage = null, targets = null, source = null, move = null, moveData = null, isSecondary = null, isSelf = null):
	if _dyn.has("runMoveEffects"):
		return JS.call_fn(_dyn["runMoveEffects"], self, [damage, targets, source, move, moveData, isSecondary, isSelf])
	var didAnything = JS.reduce(damage, Callable(self, "combineResults"))
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		if JS.seq(target, false):
			continue
		var hitResult = null
		var didSomething = null
		if target:
			if ((JS.truthy(JS.getp(moveData, "boosts"))) and (not (target.fainted))):
				hitResult = self.battle.boost(JS.getp(moveData, "boosts"), target, source, move, isSecondary, isSelf)
				didSomething = self.combineResults(didSomething, hitResult)
			if ((JS.truthy(JS.getp(moveData, "heal"))) and (not (target.fainted))):
				if (JS.to_num(target.hp) >= JS.to_num(target.maxhp)):
					self.battle.add("-fail", target, "heal")
					self.battle.attrLastMove("[still]")
					JS.setp(damage, i, self.combineResults(JS.getp(damage, i), false))
					didAnything = self.combineResults(didAnything, JS.NULL)
					continue
				var amount = JS.div((target.baseMaxhp * JS.to_num(JS.getp(JS.getp(moveData, "heal"), 0))), JS.getp(JS.getp(moveData, "heal"), 1))
				var _t4 = (JS.floor_ if (JS.to_num(self.battle.gen) < 5) else JS.round_)
				var d = self.battle.heal(JS.invoke(_t4, [amount]), target, source, move)
				if ((not (JS.truthy(d))) and ((not JS.seq(d, 0)))):
					if (not JS.is_null(d)):
						self.battle.add("-fail", source)
						self.battle.attrLastMove("[still]")
					self.battle.debug("heal interrupted")
					JS.setp(damage, i, self.combineResults(JS.getp(damage, i), false))
					didAnything = self.combineResults(didAnything, JS.NULL)
					continue
				didSomething = true
			if JS.truthy(JS.getp(moveData, "status")):
				hitResult = target.trySetStatus(JS.getp(moveData, "status"), source, (JS.getp(moveData, "ability") if JS.getp(moveData, "ability") else move))
				if ((not (hitResult)) and (JS.truthy(JS.getp(move, "status")))):
					JS.setp(damage, i, self.combineResults(JS.getp(damage, i), false))
					didAnything = self.combineResults(didAnything, JS.NULL)
					continue
				didSomething = self.combineResults(didSomething, hitResult)
			if JS.truthy(JS.getp(moveData, "forceStatus")):
				hitResult = target.setStatus(JS.getp(moveData, "forceStatus"), source, move)
				didSomething = self.combineResults(didSomething, hitResult)
			if JS.getp(moveData, "volatileStatus"):
				hitResult = target.addVolatile(JS.getp(moveData, "volatileStatus"), source, move)
				didSomething = self.combineResults(didSomething, hitResult)
			if JS.getp(moveData, "sideCondition"):
				hitResult = target.side.addSideCondition(JS.getp(moveData, "sideCondition"), source, move)
				didSomething = self.combineResults(didSomething, hitResult)
			if JS.getp(moveData, "slotCondition"):
				hitResult = target.side.addSlotCondition(target, JS.getp(moveData, "slotCondition"), source, move)
				didSomething = self.combineResults(didSomething, hitResult)
			if JS.truthy(JS.getp(moveData, "weather")):
				hitResult = self.battle.field.setWeather(JS.getp(moveData, "weather"), source, move)
				didSomething = self.combineResults(didSomething, hitResult)
			if JS.getp(moveData, "terrain"):
				hitResult = self.battle.field.setTerrain(JS.getp(moveData, "terrain"), source, move)
				didSomething = self.combineResults(didSomething, hitResult)
			if JS.getp(moveData, "pseudoWeather"):
				hitResult = self.battle.field.addPseudoWeather(JS.getp(moveData, "pseudoWeather"), source, move)
				didSomething = self.combineResults(didSomething, hitResult)
			if JS.getp(moveData, "forceSwitch"):
				hitResult = (not not (JS.truthy(self.battle.canSwitch(target.side))))
				didSomething = self.combineResults(didSomething, hitResult)
			if (((JS.getp(move, "target") == "all")) and (not (isSelf))):
				if JS.truthy(JS.getp(moveData, "onHitField")):
					hitResult = self.battle.singleEvent("HitField", moveData, {}, target, source, move)
					didSomething = self.combineResults(didSomething, hitResult)
			elif (((((JS.getp(move, "target") == "foeSide")) or ((JS.getp(move, "target") == "allySide")))) and (not (isSelf))):
				if JS.truthy(JS.getp(moveData, "onHitSide")):
					hitResult = self.battle.singleEvent("HitSide", moveData, {}, target.side, source, move)
					didSomething = self.combineResults(didSomething, hitResult)
			else:
				if JS.truthy(JS.getp(moveData, "onHit")):
					hitResult = self.battle.singleEvent("Hit", moveData, {}, target, source, move)
					didSomething = self.combineResults(didSomething, hitResult)
				if ((not (isSelf)) and (not (isSecondary))):
					self.battle.runEvent("Hit", target, source, move)
		if ((JS.seq(JS.getp(moveData, "selfdestruct"), "ifHit")) and ((not JS.seq(JS.getp(damage, i), false)))):
			self.battle.faint(source, source, move)
		if JS.getp(moveData, "selfSwitch"):
			if ((JS.truthy(self.battle.canSwitch(source.side))) and (not (JS.truthy(JS.getp(source.volatiles, "commanded"))))):
				didSomething = true
			else:
				didSomething = self.combineResults(didSomething, false)
		if (didSomething == null):
			didSomething = true
		JS.setp(damage, i, self.combineResults(JS.getp(damage, i), (false if JS.is_null(didSomething) else didSomething)))
		didAnything = self.combineResults(didAnything, didSomething)
	if ((((((not (JS.truthy(didAnything))) and ((not JS.seq(didAnything, 0))))) and (not (JS.truthy(JS.getp(moveData, "self")))))) and (not (JS.getp(moveData, "selfdestruct")))):
		if ((not (isSelf)) and (not (isSecondary))):
			if JS.seq(didAnything, false):
				self.battle.add("-fail", source)
				self.battle.attrLastMove("[still]")
		self.battle.debug("move failed because it did nothing")
	elif ((((((JS.getp(move, "selfSwitch")) and (JS.truthy(source.hp)))) and (not (JS.truthy(JS.getp(source.volatiles, "commanded")))))) and (((JS.truthy(self.battle.canSwitch(source.side))) or (JS.seq(JS.getp(move, "id"), "revivalblessing"))))):
		source.switchFlag = JS.getp(move, "id")
	return damage

func selfDrops(targets = null, source = null, move = null, moveData = null, isSecondary = null):
	if _dyn.has("selfDrops"):
		return JS.call_fn(_dyn["selfDrops"], self, [targets, source, move, moveData, isSecondary])
	var _it1 = targets
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.seq(target, false):
			continue
		if ((JS.truthy(JS.getp(moveData, "self"))) and (not (JS.getp(move, "selfDropped")))):
			if ((not (isSecondary)) and (JS.truthy(JS.getp(JS.getp(moveData, "self"), "boosts")))):
				var secondaryRoll = self.battle.random(100)
				if (((JS.type_of(JS.getp(JS.getp(moveData, "self"), "chance")) == "undefined")) or ((secondaryRoll < JS.to_num(JS.getp(JS.getp(moveData, "self"), "chance"))))):
					self.moveHit(source, source, move, JS.getp(moveData, "self"), isSecondary, true)
				if not (JS.truthy(JS.getp(move, "multihit"))):
					JS.setp(move, "selfDropped", true)
			else:
				self.moveHit(source, source, move, JS.getp(moveData, "self"), isSecondary, true)

func secondaries(targets = null, source = null, move = null, moveData = null, isSelf = null):
	if _dyn.has("secondaries"):
		return JS.call_fn(_dyn["secondaries"], self, [targets, source, move, moveData, isSelf])
	if not (JS.truthy(JS.getp(moveData, "secondaries"))):
		return null
	var _it1 = targets
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.seq(target, false):
			continue
		var secondaries = self.battle.runEvent("ModifySecondaries", target, source, moveData, JS.arr_slice(JS.getp(moveData, "secondaries")))
		var _it3 = secondaries
		var _i4 = 0
		while _i4 < _it3.size():
			var secondary = _it3[_i4]
			_i4 += 1
			var secondaryRoll = self.battle.random(100)
			var _t5 = ((JS.getp(secondary, "boosts") if JS.truthy(JS.getp(secondary, "boosts")) else JS.getp(secondary, "self")))
			var secondaryOverflow = ((JS.to_num(self.battle.gen) <= 8) if JS.truthy(_t5) else _t5)
			if (((JS.type_of(JS.getp(secondary, "chance")) == "undefined")) or ((secondaryRoll < JS.to_num(((JS.mod(JS.getp(secondary, "chance"), 256) if secondaryOverflow else JS.getp(secondary, "chance"))))))):
				self.moveHit(target, source, move, secondary, true, isSelf)

func forceSwitch(damage = null, targets = null, source = null, move = null):
	if _dyn.has("forceSwitch"):
		return JS.call_fn(_dyn["forceSwitch"], self, [damage, targets, source, move])
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		if ((((((target) and ((JS.to_num(target.hp) > 0)))) and ((JS.to_num(source.hp) > 0)))) and (JS.truthy(self.battle.canSwitch(target.side)))):
			var hitResult = self.battle.runEvent("DragOut", target, source, move)
			if JS.truthy(hitResult):
				target.forceSwitchFlag = true
			elif ((JS.seq(hitResult, false)) and ((JS.getp(move, "category") == "Status"))):
				self.battle.add("-fail", source)
				self.battle.attrLastMove("[still]")
				JS.setp(damage, i, false)
	return damage

func moveHit(targets = null, pokemon = null, moveOrMoveName = null, moveData = null, isSecondary = null, isSelf = null):
	if _dyn.has("moveHit"):
		return JS.call_fn(_dyn["moveHit"], self, [targets, pokemon, moveOrMoveName, moveData, isSecondary, isSelf])
	if not ((targets is Array)):
		targets = [targets]
	var retVal = JS.getp(JS.getp(self.spreadMoveHit(targets, pokemon, moveOrMoveName, moveData, isSecondary, isSelf), 0), 0)
	return (null if JS.seq(retVal, true) else retVal)

func applyRecoilDamage(damageDealt = null, move = null, pokemon = null):
	if _dyn.has("applyRecoilDamage"):
		return JS.call_fn(_dyn["applyRecoilDamage"], self, [damageDealt, move, pokemon])
	var recoilDamage = JS.NULL
	if JS.getp(move, "struggleRecoil"):
		recoilDamage = JS.call_fn(self.battle.clampIntRange, self.battle, [JS.round_(JS.div(pokemon.baseMaxhp, 4)), 1])
	elif ((JS.getp(move, "mindBlownRecoil")) or (JS.getp(move, "chloroblastRecoil"))):
		recoilDamage = JS.round_(JS.div(pokemon.maxhp, 2))
	elif JS.truthy(JS.getp(move, "recoil")):
		recoilDamage = JS.call_fn(self.battle.clampIntRange, self.battle, [JS.round_(JS.div((damageDealt * JS.to_num(JS.getp(JS.getp(move, "recoil"), 0))), JS.getp(JS.getp(move, "recoil"), 1))), 1])
	else:
		return JS.NULL
	var hpBeforeRecoil = pokemon.hp
	if JS.getp(move, "struggleRecoil"):
		self.battle.directDamage(recoilDamage, pokemon, pokemon, {"id": "strugglerecoil"})
	else:
		var effect = (self.dex.conditions.get_(JS.getp(move, "name")) if JS.getp(move, "mindBlownRecoil") else "recoil")
		self.battle.damage(recoilDamage, pokemon, pokemon, effect)
	self.battle.runEvent("EmergencyExit", pokemon, pokemon, null, hpBeforeRecoil)
	return recoilDamage

func getZMove(move = null, pokemon = null, skipChecks = null):
	if _dyn.has("getZMove"):
		return JS.call_fn(_dyn["getZMove"], self, [move, pokemon, skipChecks])
	var item = pokemon.getItem()
	if not (skipChecks):
		if pokemon.side.zMoveUsed:
			return null
		if not (JS.getp(item, "zMove")):
			return null
		if ((JS.truthy(JS.getp(item, "itemUser"))) and (not (JS.includes(JS.getp(item, "itemUser"), JS.getp(pokemon.species, "name"))))):
			return null
		var moveData = pokemon.getMoveData(move)
		if not (JS.truthy((null if JS.nullish(moveData) else JS.getp(moveData, "pp")))):
			return null
	if JS.getp(item, "zMoveFrom"):
		if JS.seq(JS.getp(move, "name"), JS.getp(item, "zMoveFrom")):
			return JS.getp(item, "zMove")
	elif JS.seq(JS.getp(item, "zMove"), true):
		if JS.seq(JS.getp(move, "type"), JS.getp(item, "zMoveType")):
			if (JS.getp(move, "category") == "Status"):
				return JS.getp(move, "name")
			elif JS.truthy((null if JS.nullish(JS.getp(move, "zMove")) else JS.getp(JS.getp(move, "zMove"), "basePower"))):
				return JS.getp(self.Z_MOVES, JS.getp(move, "type"))

func getActiveZMove(move = null, pokemon = null):
	if _dyn.has("getActiveZMove"):
		return JS.call_fn(_dyn["getActiveZMove"], self, [move, pokemon])
	if pokemon:
		var item = pokemon.getItem()
		if JS.seq(JS.getp(move, "name"), JS.getp(item, "zMoveFrom")):
			var zMove = self.dex.getActiveMove(JS.getp(item, "zMove"))
			JS.setp(zMove, "isZOrMaxPowered", true)
			return zMove
	if (JS.getp(move, "category") == "Status"):
		var zMove_2 = self.dex.getActiveMove(move)
		JS.setp(zMove_2, "isZ", true)
		JS.setp(zMove_2, "isZOrMaxPowered", true)
		return zMove_2
	var zMove_3 = self.dex.getActiveMove(JS.getp(self.Z_MOVES, JS.getp(move, "type")))
	JS.setp(zMove_3, "basePower", JS.getp(JS.getp(move, "zMove"), "basePower"))
	JS.setp(zMove_3, "category", JS.getp(move, "category"))
	JS.setp(zMove_3, "priority", JS.getp(move, "priority"))
	JS.setp(zMove_3, "isZOrMaxPowered", true)
	return zMove_3

func canZMove(pokemon = null):
	if _dyn.has("canZMove"):
		return JS.call_fn(_dyn["canZMove"], self, [pokemon])
	if ((pokemon.side.zMoveUsed) or (((pokemon.transformed) and (((((JS.getp(pokemon.species, "isMega")) or (JS.getp(pokemon.species, "isPrimal")))) or ((JS.getp(pokemon.species, "forme") == "Ultra"))))))):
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
		var move = self.dex.moves.get_(JS.getp(moveSlot, "move"))
		var _t3 = self.getZMove(move, pokemon, true)
		var zMoveName = (_t3 if (_t3) else "")
		if zMoveName:
			var zMove = self.dex.moves.get_(zMoveName)
			if ((not (JS.getp(zMove, "isZ"))) and ((JS.getp(zMove, "category") == "Status"))):
				zMoveName = ("Z-" + zMoveName)
			zMoves.append({"move": zMoveName, "target": JS.getp(zMove, "target")})
		else:
			zMoves.append(JS.NULL)
		if zMoveName:
			atLeastOne = true
	if ((atLeastOne) and (not (mustStruggle))):
		return zMoves

func getMaxMove(move = null, pokemon = null):
	if _dyn.has("getMaxMove"):
		return JS.call_fn(_dyn["getMaxMove"], self, [move, pokemon])
	if (JS.type_of(move) == "string"):
		move = self.dex.moves.get_(move)
	if (JS.getp(move, "name") == "Struggle"):
		return move
	if ((((pokemon.gigantamax) and (pokemon.canGigantamax))) and ((not (JS.getp(move, "category") == "Status")))):
		var gMaxMove = self.dex.moves.get_(pokemon.canGigantamax)
		if ((JS.getp(gMaxMove, "exists")) and (JS.seq(JS.getp(gMaxMove, "type"), JS.getp(move, "type")))):
			return gMaxMove
	var maxMove = self.dex.moves.get_(JS.getp(self.MAX_MOVES, (JS.getp(move, "category") if (JS.getp(move, "category") == "Status") else JS.getp(move, "type"))))
	if JS.getp(maxMove, "exists"):
		return maxMove

func getActiveMaxMove(move = null, pokemon = null):
	if _dyn.has("getActiveMaxMove"):
		return JS.call_fn(_dyn["getActiveMaxMove"], self, [move, pokemon])
	if (JS.type_of(move) == "string"):
		move = self.dex.getActiveMove(move)
	if (JS.getp(move, "name") == "Struggle"):
		return self.dex.getActiveMove(move)
	var maxMove = self.dex.getActiveMove(JS.getp(self.MAX_MOVES, (JS.getp(move, "category") if (JS.getp(move, "category") == "Status") else JS.getp(move, "type"))))
	if (not (JS.getp(move, "category") == "Status")):
		if ((pokemon.gigantamax) and (pokemon.canGigantamax)):
			var gMaxMove = self.dex.getActiveMove(pokemon.canGigantamax)
			if ((JS.getp(gMaxMove, "exists")) and (JS.seq(JS.getp(gMaxMove, "type"), JS.getp(move, "type")))):
				maxMove = gMaxMove
		if not (JS.truthy((null if JS.nullish(JS.getp(move, "maxMove")) else JS.getp(JS.getp(move, "maxMove"), "basePower")))):
			JS.throw_error(JS.error((JS.getp(move, "name") + " doesn't have a maxMove basePower"), "Error"))
			return null
		if not (JS.includes(["gmaxdrumsolo", "gmaxfireball", "gmaxhydrosnipe"], JS.getp(maxMove, "id"))):
			JS.setp(maxMove, "basePower", JS.getp(JS.getp(move, "maxMove"), "basePower"))
		JS.setp(maxMove, "category", JS.getp(move, "category"))
	JS.setp(maxMove, "baseMove", JS.getp(move, "id"))
	JS.setp(maxMove, "priority", JS.getp(move, "priority"))
	JS.setp(maxMove, "isZOrMaxPowered", true)
	return maxMove

func runZPower(move = null, pokemon = null):
	if _dyn.has("runZPower"):
		return JS.call_fn(_dyn["runZPower"], self, [move, pokemon])
	var zPower = self.dex.conditions.get_("zpower")
	if (not (JS.getp(move, "category") == "Status")):
		self.battle.attrLastMove("[zeffect]")
	elif JS.truthy((null if JS.nullish(JS.getp(move, "zMove")) else JS.getp(JS.getp(move, "zMove"), "boost"))):
		self.battle.boost(JS.getp(JS.getp(move, "zMove"), "boost"), pokemon, pokemon, zPower)
	elif (null if JS.nullish(JS.getp(move, "zMove")) else JS.getp(JS.getp(move, "zMove"), "effect")):
		var _sw1 = JS.getp(JS.getp(move, "zMove"), "effect")
		if JS.seq(_sw1, "heal"):
			self.battle.heal(pokemon.maxhp, pokemon, pokemon, zPower)
		elif JS.seq(_sw1, "healreplacement"):
			pokemon.side.addSlotCondition(pokemon, "healreplacement", pokemon, move)
		elif JS.seq(_sw1, "clearnegativeboost"):
			var boosts = {}
			var i = null
			for _k2 in JS.keys(pokemon.boosts):
				i = _k2
				if (JS.to_num(JS.getp(pokemon.boosts, i)) < 0):
					JS.setp(boosts, i, 0)
			pokemon.setBoost(boosts)
			self.battle.add("-clearnegativeboost", pokemon, "[zeffect]")
		elif JS.seq(_sw1, "redirect"):
			pokemon.addVolatile("followme", pokemon, zPower)
		elif JS.seq(_sw1, "crit2"):
			pokemon.addVolatile("focusenergy", pokemon, zPower)
		elif JS.seq(_sw1, "curse"):
			if pokemon.hasType("Ghost"):
				self.battle.heal(pokemon.maxhp, pokemon, pokemon, zPower)
			else:
				self.battle.boost({"atk": 1}, pokemon, pokemon, zPower)

func targetTypeChoices(targetType = null):
	if _dyn.has("targetTypeChoices"):
		return JS.call_fn(_dyn["targetTypeChoices"], self, [targetType])
	return PSBattleActionsMod.CHOOSABLE_TARGETS.has(targetType)

func combineResults(left = null, right = null):
	if _dyn.has("combineResults"):
		return JS.call_fn(_dyn["combineResults"], self, [left, right])
	var NOT_FAILURE = "string"
	var NULL = "object"
	var resultsPriorities = ["undefined", NOT_FAILURE, NULL, "boolean", "number"]
	if (JS.index_of(resultsPriorities, JS.type_of(left)) > JS.index_of(resultsPriorities, JS.type_of(right))):
		return left
	elif ((((JS.truthy(left)) and (not (JS.truthy(right))))) and ((not JS.seq(right, 0)))):
		return left
	elif (((JS.type_of(left) == "number")) and ((JS.type_of(right) == "number"))):
		return (JS.add(left, right))
	else:
		return right

func getDamage(source = null, target = null, move = null, suppressMessages = null):
	if _dyn.has("getDamage"):
		return JS.call_fn(_dyn["getDamage"], self, [source, target, move, suppressMessages])
	if suppressMessages == null:
		suppressMessages = false
	if (JS.type_of(move) == "string"):
		move = self.dex.getActiveMove(move)
	if (JS.type_of(move) == "number"):
		var basePower = move
		move = PSDexMod.Dex.Move.new({"basePower": basePower, "type": "???", "category": "Physical", "willCrit": false})
		JS.setp(move, "hit", 0)
	if not (target.runImmunity(move, (not suppressMessages))):
		return false
	if JS.getp(move, "ohko"):
		return (target.hp if JS.seq(self.battle.gen, 3) else target.maxhp)
	if JS.truthy(JS.getp(move, "damageCallback")):
		return JS.call_fn(JS.getp(move, "damageCallback"), self.battle, [source, target])
	if JS.seq(JS.getp(move, "damage"), "level"):
		return source.level
	elif JS.truthy(JS.getp(move, "damage")):
		return JS.getp(move, "damage")
	var category = self.battle.getCategory(move)
	var basePower_2 = JS.getp(move, "basePower")
	if JS.truthy(JS.getp(move, "basePowerCallback")):
		basePower_2 = JS.call_fn(JS.getp(move, "basePowerCallback"), self.battle, [source, target, move])
	if not (JS.truthy(basePower_2)):
		return (null if JS.seq(basePower_2, 0) else basePower_2)
	basePower_2 = JS.call_fn(self.battle.clampIntRange, self.battle, [basePower_2, 1])
	var critMult = null
	var critRatio = self.battle.runEvent("ModifyCritRatio", source, target, move, (JS.getp(move, "critRatio") if JS.truthy(JS.getp(move, "critRatio")) else 0))
	if (JS.to_num(self.battle.gen) <= 5):
		critRatio = JS.call_fn(self.battle.clampIntRange, self.battle, [critRatio, 0, 5])
		critMult = [0, 16, 8, 4, 3, 2]
	else:
		critRatio = JS.call_fn(self.battle.clampIntRange, self.battle, [critRatio, 0, 4])
		if JS.seq(self.battle.gen, 6):
			critMult = [0, 16, 8, 2, 1]
		else:
			critMult = [0, 24, 8, 2, 1]
	var moveHit = target.getMoveHitData(move)
	JS.setp(moveHit, "crit", (JS.getp(move, "willCrit") if (JS.getp(move, "willCrit")) else false))
	if (JS.getp(move, "willCrit") == null):
		if JS.truthy(critRatio):
			JS.setp(moveHit, "crit", self.battle.randomChance(1, JS.getp(critMult, critRatio)))
	if JS.getp(moveHit, "crit"):
		JS.setp(moveHit, "crit", self.battle.runEvent("CriticalHit", target, JS.NULL, move))
	basePower_2 = self.battle.runEvent("BasePower", source, target, move, basePower_2, true)
	if not (JS.truthy(basePower_2)):
		return 0
	basePower_2 = JS.call_fn(self.battle.clampIntRange, self.battle, [basePower_2, 1])
	if ((((not (JS.truthy(JS.getp(source.volatiles, "dynamax")))) and (JS.getp(move, "isMax")))) or (((JS.getp(move, "isMax")) and (JS.getp(self.dex.moves.get_(JS.getp(move, "baseMove")), "isMax"))))):
		basePower_2 = 0
	var dexMove = self.dex.moves.get_(JS.getp(move, "id"))
	if ((((((((((source.terastallized) and (((not JS.includes(source.stellarBoostedTypes, JS.getp(move, "type"))) if (source.terastallized == "Stellar") else source.hasType(JS.getp(move, "type")))))) and ((basePower_2 < 60)))) and ((JS.to_num(JS.getp(dexMove, "priority")) <= 0)))) and (not (JS.truthy(JS.getp(dexMove, "multihit")))))) and (not (((((JS.seq(JS.getp(move, "basePower"), 0)) or (JS.seq(JS.getp(move, "basePower"), 150)))) and (JS.truthy(JS.getp(move, "basePowerCallback"))))))):
		basePower_2 = 60
	var level = source.level
	var attacker = (target if JS.seq(JS.getp(move, "overrideOffensivePokemon"), "target") else source)
	var defender = (source if JS.seq(JS.getp(move, "overrideDefensivePokemon"), "source") else target)
	var isPhysical = (JS.getp(move, "category") == "Physical")
	var attackStat = (JS.getp(move, "overrideOffensiveStat") if (JS.getp(move, "overrideOffensiveStat")) else (("atk" if isPhysical else "spa")))
	var defenseStat = (JS.getp(move, "overrideDefensiveStat") if (JS.getp(move, "overrideDefensiveStat")) else (("def" if isPhysical else "spd")))
	var statTable = {"atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Spe"}
	var atkBoosts = JS.getp(attacker.boosts, attackStat)
	var defBoosts = JS.getp(defender.boosts, defenseStat)
	var ignoreNegativeOffensive = (not not (JS.getp(move, "ignoreNegativeOffensive")))
	var ignorePositiveDefensive = (not not (JS.getp(move, "ignorePositiveDefensive")))
	if JS.getp(moveHit, "crit"):
		ignoreNegativeOffensive = true
		ignorePositiveDefensive = true
	var ignoreOffensive = (not not (((JS.getp(move, "ignoreOffensive")) or (((ignoreNegativeOffensive) and ((atkBoosts < 0)))))))
	var ignoreDefensive = (not not (((JS.getp(move, "ignoreDefensive")) or (((ignorePositiveDefensive) and ((defBoosts > 0)))))))
	if ignoreOffensive:
		self.battle.debug("Negating (sp)atk boost/penalty.")
		atkBoosts = 0
	if ignoreDefensive:
		self.battle.debug("Negating (sp)def boost/penalty.")
		defBoosts = 0
	var attack = attacker.calculateStat(attackStat, atkBoosts, 1, source)
	var defense = defender.calculateStat(defenseStat, defBoosts, 1, target)
	attackStat = (("atk" if (category == "Physical") else "spa"))
	attack = self.battle.runEvent(("Modify" + JS.getp(statTable, attackStat)), source, target, move, attack)
	defense = self.battle.runEvent(("Modify" + JS.getp(statTable, defenseStat)), target, source, move, defense)
	if (((((JS.to_num(self.battle.gen) <= 4)) and (JS.includes(["explosion", "selfdestruct"], JS.getp(move, "id"))))) and ((defenseStat == "def"))):
		defense = JS.call_fn(self.battle.clampIntRange, self.battle, [JS.floor_(JS.div(defense, 2)), 1])
	var tr_ = self.battle.trunc
	var baseDamage = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [JS.div(JS.invoke(tr_, [((JS.invoke(tr_, [(JS.div((2 * level), 5) + 2)]) * basePower_2) * attack)]), defense)]), 50)])
	return self.modifyDamage(baseDamage, source, target, move, suppressMessages)

func modifyDamage(baseDamage = null, pokemon = null, target = null, move = null, suppressMessages = null):
	if _dyn.has("modifyDamage"):
		return JS.call_fn(_dyn["modifyDamage"], self, [baseDamage, pokemon, target, move, suppressMessages])
	if suppressMessages == null:
		suppressMessages = false
	var tr_ = self.battle.trunc
	if not (JS.getp(move, "type")):
		JS.setp(move, "type", "???")
	var type = JS.getp(move, "type")
	baseDamage = baseDamage + 2
	if JS.getp(move, "spreadHit"):
		var spreadModifier = (0.5 if (self.battle.gameType == "freeforall") else 0.75)
		self.battle.debug(("Spread modifier: " + JS.string(spreadModifier)))
		baseDamage = self.battle.modify(baseDamage, spreadModifier)
	elif ((JS.seq(JS.getp(move, "multihitType"), "parentalbond")) and ((JS.to_num(JS.getp(move, "hit")) > 1))):
		var bondModifier = (0.25 if (JS.to_num(self.battle.gen) > 6) else 0.5)
		self.battle.debug(("Parental Bond modifier: " + JS.string(bondModifier)))
		baseDamage = self.battle.modify(baseDamage, bondModifier)
	baseDamage = self.battle.priorityEvent("WeatherModifyDamage", pokemon, target, move, baseDamage)
	var isCrit = JS.getp(target.getMoveHitData(move), "crit")
	if isCrit:
		baseDamage = JS.invoke(tr_, [(baseDamage * ((JS.getp(move, "critModifier") if JS.truthy(JS.getp(move, "critModifier")) else ((1.5 if (JS.to_num(self.battle.gen) >= 6) else 2)))))])
	baseDamage = self.battle.randomizer(baseDamage)
	if (not (type == "???")):
		var stab = 1
		var isSTAB = ((((JS.getp(move, "forceSTAB")) or (pokemon.hasType(type)))) or (JS.includes(pokemon.getTypes(false, true), type)))
		if isSTAB:
			stab = 1.5
		if JS.seq(pokemon.terastallized, "Stellar"):
			if ((not (JS.includes(pokemon.stellarBoostedTypes, type))) or (JS.getp(move, "stellarBoosted"))):
				stab = (2 if isSTAB else [4915, 4096])
				JS.setp(move, "stellarBoosted", true)
				if (not (JS.getp(pokemon.species, "name") == "Terapagos-Stellar")):
					pokemon.stellarBoostedTypes.append(type)
		else:
			if ((JS.seq(pokemon.terastallized, type)) and (JS.includes(pokemon.getTypes(false, true), type))):
				stab = 2
			stab = self.battle.runEvent("ModifySTAB", pokemon, target, move, stab)
		baseDamage = self.battle.modify(baseDamage, stab)
	var typeMod = target.runEffectiveness(move)
	typeMod = JS.call_fn(self.battle.clampIntRange, self.battle, [typeMod, -6, 6])
	JS.setp(target.getMoveHitData(move), "typeMod", typeMod)
	if (typeMod > 0):
		if not (suppressMessages):
			self.battle.add("-supereffective", target)
		var i = 0
		while (i < typeMod):
			baseDamage = baseDamage * 2
			i = i + 1
	if (typeMod < 0):
		if not (suppressMessages):
			self.battle.add("-resisted", target)
		var i_2 = 0
		while (i_2 > typeMod):
			baseDamage = JS.invoke(tr_, [JS.div(baseDamage, 2)])
			i_2 = i_2 - 1
	if ((isCrit) and (not (suppressMessages))):
		self.battle.add("-crit", target)
	if ((((JS.seq(pokemon.status, "brn")) and ((JS.getp(move, "category") == "Physical")))) and (not (pokemon.hasAbility("guts")))):
		if (((JS.to_num(self.battle.gen) < 6)) or ((not JS.seq(JS.getp(move, "id"), "facade")))):
			baseDamage = self.battle.modify(baseDamage, 0.5)
	if ((JS.seq(self.battle.gen, 5)) and (not (JS.truthy(baseDamage)))):
		baseDamage = 1
	baseDamage = self.battle.runEvent("ModifyDamage", pokemon, target, move, baseDamage)
	var bypassProtect = JS.getp(target.getMoveHitData(move), "bypassProtect")
	if JS.truthy(bypassProtect):
		baseDamage = self.battle.modify(baseDamage, 0.25)
		if (((not JS.seq(bypassProtect, true))) and ((JS.getp(bypassProtect, "effectType") == "Ability"))):
			self.battle.add("-ability", pokemon, JS.getp(bypassProtect, "name"))
		self.battle.add("-zbroken", target)
	if (((not JS.seq(self.battle.gen, 5))) and (not (JS.truthy(baseDamage)))):
		return 1
	return JS.invoke(tr_, [baseDamage, 16])

func getConfusionDamage(pokemon = null, basePower = null):
	if _dyn.has("getConfusionDamage"):
		return JS.call_fn(_dyn["getConfusionDamage"], self, [pokemon, basePower])
	var tr_ = self.battle.trunc
	var attack = pokemon.calculateStat("atk", JS.getp(pokemon.boosts, "atk"))
	var defense = pokemon.calculateStat("def", JS.getp(pokemon.boosts, "def"))
	var level = pokemon.level
	var baseDamage = (JS.invoke(tr_, [JS.div(JS.invoke(tr_, [JS.div(JS.invoke(tr_, [((JS.invoke(tr_, [(JS.div((2 * level), 5) + 2)]) * basePower) * attack)]), defense)]), 50)]) + 2)
	var damage = JS.invoke(tr_, [baseDamage, 16])
	damage = self.battle.randomizer(damage)
	return JS.max_(1, damage)

func canMegaEvo(pokemon = null):
	if _dyn.has("canMegaEvo"):
		return JS.call_fn(_dyn["canMegaEvo"], self, [pokemon])
	var species = pokemon.baseSpecies
	var altForme = (self.dex.species.get_(JS.getp(JS.getp(species, "otherFormes"), 0)) if JS.truthy(JS.getp(species, "otherFormes")) else JS.getp(species, "otherFormes"))
	var item = pokemon.getItem()
	if (((((((((((((JS.to_num(self.battle.gen) <= 7)) or (JS.call_method(self.battle.ruleTable, "has", ["+tag:past"])))) or (JS.call_method(self.battle.ruleTable, "has", ["+tag:future"])))) and ((null if JS.nullish(altForme) else JS.getp(altForme, "isMega"))))) and ((null if JS.nullish(altForme) else JS.getp(altForme, "requiredMove"))))) and (JS.includes(pokemon.baseMoves, JS.invoke(PSDexMod.toID, [JS.getp(altForme, "requiredMove")]))))) and (not (JS.getp(item, "zMove")))):
		return JS.getp(altForme, "name")
	if not (JS.truthy(JS.getp(item, "megaStone"))):
		return JS.NULL
	var megaEvolution = JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "name"))
	if ((megaEvolution) and ((JS.to_num(JS.getp(self.dex.species.get_(megaEvolution), "gen")) >= 9))):
		return megaEvolution
	megaEvolution = JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "baseSpecies"))
	return (megaEvolution if ((megaEvolution) and ((not JS.seq(megaEvolution, JS.getp(species, "name"))))) else JS.NULL)

func canUltraBurst(pokemon = null):
	if _dyn.has("canUltraBurst"):
		return JS.call_fn(_dyn["canUltraBurst"], self, [pokemon])
	if ((JS.includes(["Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane"], JS.getp(pokemon.baseSpecies, "name"))) and (JS.seq(JS.getp(pokemon.getItem(), "id"), "ultranecroziumz"))):
		return "Necrozma-Ultra"
	return JS.NULL

func runMegaEvo(pokemon = null):
	if _dyn.has("runMegaEvo"):
		return JS.call_fn(_dyn["runMegaEvo"], self, [pokemon])
	var speciesid = (pokemon.canMegaEvo if (pokemon.canMegaEvo) else pokemon.canUltraBurst)
	if not (speciesid):
		return false
	pokemon.formeChange(speciesid, pokemon.getItem(), true)
	var wasMega = pokemon.canMegaEvo
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if wasMega:
			ally.canMegaEvo = false
		else:
			ally.canUltraBurst = JS.NULL
	self.battle.runEvent("AfterMega", pokemon)
	return true

func canTerastallize(pokemon = null):
	if _dyn.has("canTerastallize"):
		return JS.call_fn(_dyn["canTerastallize"], self, [pokemon])
	if ((((JS.getp(pokemon.getItem(), "zMove")) or (pokemon.canMegaEvo))) or ((not JS.seq(self.dex.gen, 9)))):
		return JS.NULL
	return pokemon.teraType

func terastallize(pokemon = null):
	if _dyn.has("terastallize"):
		return JS.call_fn(_dyn["terastallize"], self, [pokemon])
	if (((((JS.getp(pokemon.species, "baseSpecies") == "Ogerpon")) and (not (JS.includes(["Fire", "Grass", "Rock", "Water"], pokemon.teraType))))) and (((not (pokemon.illusion)) or ((JS.getp(pokemon.illusion.species, "baseSpecies") == "Ogerpon"))))):
		self.battle.hint("If Ogerpon Terastallizes into a type other than Fire, Grass, Rock, or Water, the game crashes.", false, pokemon.side)
		return null
	if ((pokemon.illusion) and (JS.includes(["Ogerpon", "Terapagos"], JS.getp(pokemon.illusion.species, "baseSpecies")))):
		self.battle.singleEvent("End", self.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
	var type = pokemon.teraType
	self.battle.add("-terastallize", pokemon, type)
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
		var ogerponSpecies = JS.invoke(PSDexMod.toID, [(JS.getp(pokemon.species, "battleOnly") if JS.truthy(JS.getp(pokemon.species, "battleOnly")) else JS.getp(pokemon.species, "id"))])
		ogerponSpecies = JS.string(ogerponSpecies) + ("tealtera" if JS.seq(ogerponSpecies, "ogerpon") else "tera")
		pokemon.formeChange(ogerponSpecies, JS.NULL, true)
	if (JS.getp(pokemon.species, "name") == "Terapagos-Terastal"):
		pokemon.formeChange("Terapagos-Stellar", JS.NULL, true)
	if (((((JS.getp(pokemon.species, "baseSpecies") == "Morpeko")) and (not (pokemon.transformed)))) and ((not JS.seq(JS.getp(pokemon.baseSpecies, "id"), JS.getp(pokemon.species, "id"))))):
		pokemon.formeRegression = true
		pokemon.baseSpecies = pokemon.species
		pokemon.details = pokemon.getUpdatedDetails()
	self.battle.runEvent("AfterTerastallization", pokemon)

