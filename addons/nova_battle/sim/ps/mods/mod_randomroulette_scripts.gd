class_name PSModRandomrouletteScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/randomroulette/scripts.ts.

static var Scripts: Dictionary = {
	"start": JSFunction.new(PSModRandomrouletteScripts._Scripts_start_1, true),
}

static func _Scripts_start_1(this_):
	this_.gen = this_.random(1, 10)
	var format = PSDexMod.Dex.formats.get_(("gen" + JS.string(this_.gen) + "randombattle@@@" + JS.join(([] + JS.iter(JS.getp(this_.format, "ruleset")) + JS.iter(((JS.getp(this_.format, "customRules") if JS.truthy(JS.getp(this_.format, "customRules")) else [])))), ",")))
	this_.dex = PSDexMod.Dex.forFormat(format)
	this_.ruleTable = this_.dex.formats.getRuleTable(format)
	this_.teamGenerator = PSTeamsMod.Teams.getGenerator(format)
	this_.actions.battle = this_
	this_.actions.dex = this_.dex
	if JS.truthy(JS.getp(JS.getp(this_.actions.dex.data, "Scripts"), "actions")):
		JS.assign(this_.actions, JS.getp(JS.getp(this_.actions.dex.data, "Scripts"), "actions"))
	if JS.truthy(JS.getp(format, "actions")):
		JS.assign(this_.actions, JS.getp(format, "actions"))
	for _k1 in JS.keys(JS.getp(this_.dex.data, "Scripts")):
		var i = _k1
		var entry = JS.getp(JS.getp(this_.dex.data, "Scripts"), i)
		if (JS.type_of(entry) == "function"):
			JS.setp((this_), i, entry)
	var _it2 = JS.iter(JS.call_method(this_.ruleTable, "keys", []))
	var _i3 = 0
	while _i3 < _it2.size():
		var rule = _it2[_i3]
		_i3 += 1
		if "+*-!".contains(JS.char_at(rule, 0)):
			continue
		var subFormat = this_.dex.formats.get_(rule)
		if JS.getp(subFormat, "exists"):
			var _f4 = func(val = null):
				return ((val.begins_with("on")) and (not (JS.includes(["onBegin", "onTeamPreview", "onBattleStart", "onValidateRule", "onValidateTeam", "onChangeSet", "onValidateSet"], val))))
			var hasEventHandler = JS.some(JS.keys(subFormat), _f4)
			if hasEventHandler:
				this_.field.addPseudoWeather(rule)
	var _it5 = this_.sides
	var _i6 = 0
	while _i6 < _it5.size():
		var side = _it5[_i6]
		_i6 += 1
		JS.call_method(this_.teamGenerator, "setSeed", [PSPRNG.generateSeed()])
		var team = JS.call_method(this_.teamGenerator, "getTeam", [])
		side.team = team
		side.pokemon = []
		var i_2 = 0
		while (((i_2 < JS.to_num(JS.getp(team, "length")))) and ((i_2 < 24))):
			side.pokemon.append(PSPokemon.new(JS.getp(team, i_2), side))
			JS.getp(side.pokemon, i_2).position = i_2
			i_2 = i_2 + 1
		side.dynamaxUsed = (not JS.seq(this_.gen, 8))
	if this_.deserialized:
		return null
	var _f7 = func(side_2 = null):
		return (not not (side_2))
	if not (JS.every(this_.sides, _f7)):
		JS.throw_error(JS.error(("Missing sides: " + JS.join(this_.sides, ",")), "Error"))
		return null
	if this_.started:
		JS.throw_error(JS.error("Battle already started", "Error"))
		return null
	this_.started = true
	if (this_.gameType == "multi"):
		JS.getp(this_.sides, 1).foe = JS.getp(this_.sides, 2)
		JS.getp(this_.sides, 0).foe = JS.getp(this_.sides, 3)
		JS.getp(this_.sides, 2).foe = JS.getp(this_.sides, 1)
		JS.getp(this_.sides, 3).foe = JS.getp(this_.sides, 0)
		JS.getp(this_.sides, 1).allySide = JS.getp(this_.sides, 3)
		JS.getp(this_.sides, 0).allySide = JS.getp(this_.sides, 2)
		JS.getp(this_.sides, 2).allySide = JS.getp(this_.sides, 0)
		JS.getp(this_.sides, 3).allySide = JS.getp(this_.sides, 1)
		JS.getp(this_.sides, 2).sideConditions = JS.getp(this_.sides, 0).sideConditions
		JS.getp(this_.sides, 3).sideConditions = JS.getp(this_.sides, 1).sideConditions
	else:
		JS.getp(this_.sides, 1).foe = JS.getp(this_.sides, 0)
		JS.getp(this_.sides, 0).foe = JS.getp(this_.sides, 1)
		if (this_.sides.size() > 2):
			JS.getp(this_.sides, 2).foe = JS.getp(this_.sides, 3)
			JS.getp(this_.sides, 3).foe = JS.getp(this_.sides, 2)
	this_.add("gen", this_.gen)
	this_.add("tier", JS.getp(format, "name"))
	if this_.rated:
		if JS.seq(this_.rated, "Rated battle"):
			this_.rated = true
		this_.add("rated", (this_.rated if (JS.type_of(this_.rated) == "string") else ""))
	(null if JS.nullish(JS.getp(this_.format, "onBegin")) else JS.call_fn(JS.getp(this_.format, "onBegin"), this_, []))
	var _it8 = JS.iter(JS.call_method(this_.ruleTable, "keys", []))
	var _i9 = 0
	while _i9 < _it8.size():
		var rule_2 = _it8[_i9]
		_i9 += 1
		if "+*-!".contains(JS.char_at(rule_2, 0)):
			continue
		var subFormat_2 = this_.dex.formats.get_(rule_2)
		(null if JS.nullish(JS.getp(subFormat_2, "onBegin")) else JS.call_fn(JS.getp(subFormat_2, "onBegin"), this_, []))
	var _f10 = func(side_3 = null):
		return (not JS.getp(side_3.pokemon, 0))
	if JS.some(this_.sides, _f10):
		JS.throw_error(JS.error("Battle not started: A player has an empty team.", "Error"))
		return null
	if this_.debugMode:
		this_.checkEVBalance()
	if JS.truthy(JS.getp(format, "customRules")):
		var plural = ("" if JS.seq(JS.getp(format, "customRules").size(), 1) else "s")
		var open = (" open" if (JS.getp(format, "customRules").size() <= 5) else "")
		this_.add(("raw|<div class=\"infobox\"><details class=\"readmore\"" + open + "><summary><strong>" + JS.string(JS.getp(format, "customRules").size()) + " custom rule" + plural + ":</strong></summary> " + JS.join(JS.getp(format, "customRules"), ", ") + "</details></div>"))
	this_.runPickTeam()
	this_.queue.addChoice({"choice": "start"})
	this_.midTurn = true
	if not (this_.requestState):
		this_.turnLoop()

