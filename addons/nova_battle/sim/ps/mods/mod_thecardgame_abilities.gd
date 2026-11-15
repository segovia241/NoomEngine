class_name PSModThecardgameAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/thecardgame/abilities.ts.

static var Abilities: Dictionary = {
	"aerilate": {"inherit": true, "onModifyType": JSFunction.new(PSModThecardgameAbilities._aerilate_onModifyType_1, true)},
	"eartheater": {"inherit": true, "onTryHit": JSFunction.new(PSModThecardgameAbilities._eartheater_onTryHit_2, true)},
	"fairyaura": {"inherit": true, "onAnyBasePower": JSFunction.new(PSModThecardgameAbilities._fairyaura_onAnyBasePower_3, true)},
	"galewings": {"inherit": true, "onModifyPriority": JSFunction.new(PSModThecardgameAbilities._galewings_onModifyPriority_4, true)},
	"mimicry": {"inherit": true, "onTerrainChange": JSFunction.new(PSModThecardgameAbilities._mimicry_onTerrainChange_5, true)},
	"pixilate": {"inherit": true, "onModifyType": JSFunction.new(PSModThecardgameAbilities._pixilate_onModifyType_6, true)},
	"purifyingsalt": {"inherit": true, "onSourceModifyAtk": JSFunction.new(PSModThecardgameAbilities._purifyingsalt_onSourceModifyAtk_7, true), "onSourceModifySpA": JSFunction.new(PSModThecardgameAbilities._purifyingsalt_onSourceModifySpA_8, true)},
	"rattled": {"inherit": true, "onDamagingHit": JSFunction.new(PSModThecardgameAbilities._rattled_onDamagingHit_9, true)},
	"refrigerate": {"inherit": true, "onModifyType": JSFunction.new(PSModThecardgameAbilities._refrigerate_onModifyType_10, true)},
	"rockypayload": {"inherit": true, "onModifyAtk": JSFunction.new(PSModThecardgameAbilities._rockypayload_onModifyAtk_11, true), "onModifySpA": JSFunction.new(PSModThecardgameAbilities._rockypayload_onModifySpA_12, true)},
	"sandforce": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameAbilities._sandforce_onBasePower_13, true)},
	"swarm": {"inherit": true, "onModifyAtk": JSFunction.new(PSModThecardgameAbilities._swarm_onModifyAtk_14, true), "onModifySpA": JSFunction.new(PSModThecardgameAbilities._swarm_onModifySpA_15, true)},
	"thickfat": {"inherit": true, "onSourceModifyAtk": JSFunction.new(PSModThecardgameAbilities._thickfat_onSourceModifyAtk_16, true), "onSourceModifySpA": JSFunction.new(PSModThecardgameAbilities._thickfat_onSourceModifySpA_17, true)},
	"mountaineer": {"inherit": true, "onTryHit": JSFunction.new(PSModThecardgameAbilities._mountaineer_onTryHit_18, true)},
}

static func _aerilate_onModifyType_1(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if (((((((JS.getp(move, "type") == "Normal")) and (not (JS.includes(noModifyType, JS.getp(move, "id")))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _eartheater_onTryHit_2(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Fighting"))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Earth Eater")
		return JS.NULL

static func _fairyaura_onAnyBasePower_3(battle, basePower = null, source = null, target = null, move = null):
	if ((((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status")))) or ((not (JS.getp(move, "type") == "Psychic")))):
		return null
	if not ((null if JS.nullish(JS.getp(move, "auraBooster")) else JS.getp(move, "auraBooster").hasAbility("Fairy Aura"))):
		JS.setp(move, "auraBooster", JS.getp(battle.effectState, "target"))
	if (not JS.seq(JS.getp(move, "auraBooster"), JS.getp(battle.effectState, "target"))):
		return null
	return battle.chainModify([(3072 if JS.getp(move, "hasAuraBreak") else 5448), 4096])

static func _galewings_onModifyPriority_4(battle, priority = null, pokemon = null, target = null, move = null):
	if ((((null if JS.nullish(move) else JS.getp(move, "type")) == "Normal")) and (JS.seq(pokemon.hp, pokemon.maxhp))):
		return (priority + 1)

static func _mimicry_onTerrainChange_5(battle, pokemon = null):
	var types = null
	var _sw1 = battle.field.terrain
	if JS.seq(_sw1, "electricterrain"):
		types = ["Electric"]
	elif JS.seq(_sw1, "grassyterrain"):
		types = ["Grass"]
	elif JS.seq(_sw1, "mistyterrain") or JS.seq(_sw1, "psychicterrain"):
		types = ["Psychic"]
	else:
		types = JS.getp(pokemon.baseSpecies, "types")
	var oldTypes = pokemon.getTypes()
	if ((JS.seq(JS.join(oldTypes), JS.join(types))) or (not (pokemon.setType(types)))):
		return null
	if ((JS.truthy(battle.field.terrain)) or (pokemon.transformed)):
		battle.add("-start", pokemon, "typechange", JS.join(types, "/"), "[from] ability: Mimicry")
		if not (JS.truthy(battle.field.terrain)):
			battle.hint("Transform Mimicry changes you to your original un-transformed types.")
	else:
		battle.add("-activate", pokemon, "ability: Mimicry")
		battle.add("-end", pokemon, "typechange", "[silent]")

static func _pixilate_onModifyType_6(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if (((((((JS.getp(move, "type") == "Normal")) and (not (JS.includes(noModifyType, JS.getp(move, "id")))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", "Psychic")
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _purifyingsalt_onSourceModifyAtk_7(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Psychic"):
		battle.debug("Purifying Salt weaken")
		return battle.chainModify(0.5)

static func _purifyingsalt_onSourceModifySpA_8(battle, spa = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Psychic"):
		battle.debug("Purifying Salt weaken")
		return battle.chainModify(0.5)

static func _rattled_onDamagingHit_9(battle, damage = null, target = null, source = null, move = null):
	if JS.includes(["Dark", "Grass", "Psychic"], JS.getp(move, "type")):
		battle.boost({"spe": 1})

static func _refrigerate_onModifyType_10(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if (((((((JS.getp(move, "type") == "Normal")) and (not (JS.includes(noModifyType, JS.getp(move, "id")))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", "Water")
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _rockypayload_onModifyAtk_11(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fighting"):
		battle.debug("Rocky Payload boost")
		return battle.chainModify(1.5)

static func _rockypayload_onModifySpA_12(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fighting"):
		battle.debug("Rocky Payload boost")
		return battle.chainModify(1.5)

static func _sandforce_onBasePower_13(battle, basePower = null, attacker = null, defender = null, move = null):
	if battle.field.isWeather("sandstorm"):
		if (((JS.getp(move, "type") == "Fighting")) or ((JS.getp(move, "type") == "Steel"))):
			battle.debug("Sand Force boost")
			return battle.chainModify([5325, 4096])

static func _swarm_onModifyAtk_14(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Grass")) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Swarm boost")
		return battle.chainModify(1.5)

static func _swarm_onModifySpA_15(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Grass")) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Swarm boost")
		return battle.chainModify(1.5)

static func _thickfat_onSourceModifyAtk_16(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Water")) or ((JS.getp(move, "type") == "Fire"))):
		battle.debug("Thick Fat weaken")
		return battle.chainModify(0.5)

static func _thickfat_onSourceModifySpA_17(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Water")) or ((JS.getp(move, "type") == "Fire"))):
		battle.debug("Thick Fat weaken")
		return battle.chainModify(0.5)

static func _mountaineer_onTryHit_18(battle, target = null, source = null, move = null):
	if (((JS.getp(move, "type") == "Fighting")) and (not (JS.truthy(target.activeTurns)))):
		battle.add("-immune", target, "[from] ability: Mountaineer")
		return JS.NULL

