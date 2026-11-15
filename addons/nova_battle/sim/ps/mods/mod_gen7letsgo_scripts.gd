class_name PSModGen7letsgoScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen7letsgo/scripts.ts.

static var Scripts: Dictionary = {
	"inherit": "gen7",
	"init": JSFunction.new(PSModGen7letsgoScripts._Scripts_init_1, true),
	"actions": {"inherit": true, "canMegaEvo": JSFunction.new(PSModGen7letsgoScripts._actions_canMegaEvo_2, true), "canMegaEvoX": JSFunction.new(PSModGen7letsgoScripts._actions_canMegaEvoX_3, true), "canMegaEvoY": JSFunction.new(PSModGen7letsgoScripts._actions_canMegaEvoY_4, true), "runMegaEvo": JSFunction.new(PSModGen7letsgoScripts._actions_runMegaEvo_5, true), "runMegaEvoX": JSFunction.new(PSModGen7letsgoScripts._actions_runMegaEvoX_6, true), "runMegaEvoY": JSFunction.new(PSModGen7letsgoScripts._actions_runMegaEvoY_7, true)},
	"statModify": JSFunction.new(PSModGen7letsgoScripts._Scripts_statModify_8, true),
}

static func checkMegaForme(species = null, forme = null, battle = null):
	var baseSpecies = battle.dex.species.get_(JS.getp(species, "baseSpecies"))
	var altForme = battle.dex.species.get_((JS.getp(baseSpecies, "name") + "-" + forme))
	if ((((((JS.getp(altForme, "exists")) and ((JS.to_num(JS.getp(altForme, "gen")) <= 7)))) and (not (battle.ruleTable.isBannedSpecies(altForme))))) and (not (battle.ruleTable.isBanned("tag:mega")))):
		return JS.getp(altForme, "name")
	return JS.NULL

static func _Scripts_init_1(this_):
	JS.setp(this_.modData("Abilities", "noability"), "isNonstandard", JS.NULL)
	for _k1 in JS.keys(JS.getp(this_.data, "Pokedex")):
		var i = _k1
		JS.setp(this_.modData("Pokedex", i), "abilities", {"0": "No Ability"})
		JS.del(this_.modData("Pokedex", i), "requiredItem")

static func _actions_canMegaEvo_2(this_, pokemon = null):
	return PSModGen7letsgoScripts.checkMegaForme(pokemon.baseSpecies, "Mega", this_.battle)

static func _actions_canMegaEvoX_3(this_, pokemon = null):
	return PSModGen7letsgoScripts.checkMegaForme(pokemon.baseSpecies, "Mega-X", this_.battle)

static func _actions_canMegaEvoY_4(this_, pokemon = null):
	return PSModGen7letsgoScripts.checkMegaForme(pokemon.baseSpecies, "Mega-Y", this_.battle)

static func _actions_runMegaEvo_5(this_, pokemon = null):
	var _t1 = (pokemon.canMegaEvo if (pokemon.canMegaEvo) else pokemon.canMegaEvoX)
	var speciesid = (_t1 if (_t1) else pokemon.canMegaEvoY)
	if not (speciesid):
		return false
	pokemon.formeChange(speciesid, JS.NULL, true)
	this_.battle.add("-mega", pokemon, JS.getp(this_.dex.species.get_(speciesid), "baseSpecies"))
	pokemon.formeRegression = true
	var _it2 = pokemon.side.pokemon
	var _i3 = 0
	while _i3 < _it2.size():
		var ally = _it2[_i3]
		_i3 += 1
		ally.canMegaEvo = false
		ally.canMegaEvoX = false
		ally.canMegaEvoY = false
	this_.battle.runEvent("AfterMega", pokemon)
	return true

static func _actions_runMegaEvoX_6(this_, pokemon = null):
	if not (pokemon.canMegaEvoX):
		return false
	pokemon.canMegaEvoY = false
	return this_.runMegaEvo(pokemon)

static func _actions_runMegaEvoY_7(this_, pokemon = null):
	if not (pokemon.canMegaEvoY):
		return false
	pokemon.canMegaEvoX = false
	return this_.runMegaEvo(pokemon)

static func _Scripts_statModify_8(this_, baseStats = null, set_ = null, statName = null):
	var tr_ = this_.trunc
	var stat = JS.getp(baseStats, statName)
	if (statName == "hp"):
		return JS.add(JS.invoke(tr_, [(JS.div((JS.invoke(tr_, [(JS.add((2 * stat), JS.getp(JS.getp(set_, "ivs"), statName)) + 100)]) * JS.getp(set_, "level")), 100) + 10)]), JS.getp(JS.getp(set_, "evs"), statName))
	stat = JS.invoke(tr_, [((JS.div((JS.invoke(tr_, [JS.add((2 * stat), JS.getp(JS.getp(set_, "ivs"), statName))]) * JS.getp(set_, "level")), 100) + 5))])
	var nature = this_.dex.natures.get_(JS.getp(set_, "nature"))
	if JS.seq(JS.getp(nature, "plus"), statName):
		stat = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [(stat * 110), 16]), 100)])
	elif JS.seq(JS.getp(nature, "minus"), statName):
		stat = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [(stat * 90), 16]), 100)])
	JS.setp(set_, "happiness", 70)
	var friendshipValue = JS.invoke(tr_, [(((JS.div(JS.div(JS.getp(set_, "happiness"), 255), 10) + 1)) * 100)])
	stat = JS.invoke(tr_, [JS.div((stat * friendshipValue), 100)])
	stat = stat + JS.getp(JS.getp(set_, "evs"), statName)
	return stat

