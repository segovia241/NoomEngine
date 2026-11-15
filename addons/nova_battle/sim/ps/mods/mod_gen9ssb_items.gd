class_name PSModGen9ssbItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9ssb/items.ts.

static var Items: Dictionary = {
	"lilligantiumz": {"name": "Lilligantium Z", "spritenum": 633, "onTakeItem": false, "zMove": "Aura Rain", "zMoveFrom": "Quiver Dance", "itemUser": ["Lilligant"], "desc": "If held by a Lilligant with Quiver Dance, it can use Aura Rain."},
	"flygonite": {"name": "Flygonite", "spritenum": 111, "itemUser": ["Flygon"], "megaStone": {"Flygon": "Trapinch"}, "onTakeItem": JSFunction.new(PSModGen9ssbItems._flygonite_onTakeItem_1, true), "desc": "If held by a Flygon, this item allows it to Mega Evolve in battle."},
	"irpatuziniumz": {"name": "Irpatuzinium Z", "spritenum": 648, "onTakeItem": false, "zMove": "Bibbidi-Bobbidi-Rands", "zMoveFrom": "Fleur Cannon", "itemUser": ["Mr. Mime"], "desc": "If held by a Mr. Mime with Fleur Cannon, it can use Bibbidi-Bobbidi-Rands."},
	"gardevoirite": {"inherit": true, "itemUser": ["Ralts"], "megaStone": {"Ralts": "Gardevoir-Mega"}, "desc": "If held by a Ralts, this item allows it to Mega Evolve in battle."},
	"pearyumz": {"name": "Pearyum Z", "spritenum": 647, "onTakeItem": false, "zMove": "1000 Gears", "zMoveFrom": "Gear Grind", "itemUser": ["Klinklang"], "desc": "If held by a Klinklang with Gear Grind, it can use 1000 Gears."},
	"rainiumz": {"name": "Rainium Z", "spritenum": 652, "onTakeItem": false, "zMove": "Hatsune Miku's Lucky Orb", "zMoveFrom": "Sparkling Aria", "itemUser": ["Xerneas"], "desc": "If held by a Xerneas with Sparkling Aria, it can use Hatsune Miku's Lucky Orb."},
	"eviolite": {"inherit": true, "onModifyDef": JSFunction.new(PSModGen9ssbItems._eviolite_onModifyDef_2, true), "onModifySpD": JSFunction.new(PSModGen9ssbItems._eviolite_onModifySpD_3, true)},
	"focusband": {"inherit": true, "onDamage": JSFunction.new(PSModGen9ssbItems._focusband_onDamage_4, true)},
	"quickclaw": {"inherit": true, "onFractionalPriority": JSFunction.new(PSModGen9ssbItems._quickclaw_onFractionalPriority_5, true)},
	"lifeorb": {"inherit": true, "onAfterMoveSecondarySelf": JSFunction.new(PSModGen9ssbItems._lifeorb_onAfterMoveSecondarySelf_6, true)},
	"safetygoggles": {"inherit": true, "onImmunity": JSFunction.new(PSModGen9ssbItems._safetygoggles_onImmunity_7, true)},
	"utilityumbrella": {"inherit": true, "onStart": JSFunction.new(PSModGen9ssbItems._utilityumbrella_onStart_8, true), "onUpdate": JSFunction.new(PSModGen9ssbItems._utilityumbrella_onUpdate_9, true), "onEnd": JSFunction.new(PSModGen9ssbItems._utilityumbrella_onEnd_10, true)},
}

static func _flygonite_onTakeItem_1(battle, item = null, source = null):
	return (not (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(source.baseSpecies, "baseSpecies"))))

static func _eviolite_onModifyDef_2(battle, def = null, pokemon = null):
	if ((JS.getp(pokemon.baseSpecies, "nfe")) or (JS.seq(JS.getp(pokemon.species, "id"), "pichuspikyeared"))):
		return battle.chainModify(1.5)

static func _eviolite_onModifySpD_3(battle, spd = null, pokemon = null):
	if ((JS.getp(pokemon.baseSpecies, "nfe")) or (JS.seq(JS.getp(pokemon.species, "id"), "pichuspikyeared"))):
		return battle.chainModify(1.5)

static func _focusband_onDamage_4(battle, damage = null, target = null, source = null, effect = null):
	var chance = (2 if target.hasAbility("adorablegrace") else 1)
	if ((((battle.randomChance(chance, 10)) and ((damage >= JS.to_num(target.hp))))) and (((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"))):
		battle.add("-activate", target, "item: Focus Band")
		return (target.hp - 1)

static func _quickclaw_onFractionalPriority_5(battle, priority = null, pokemon = null):
	var chance = (2 if pokemon.hasAbility("adorablegrace") else 1)
	if (((priority <= 0)) and (battle.randomChance(chance, 5))):
		battle.add("-activate", pokemon, "item: Quick Claw")
		return 0.1

static func _lifeorb_onAfterMoveSecondarySelf_6(battle, source = null, target = null, move = null):
	if ((((((((source) and ((not JS.seq(source, target))))) and (JS.truthy(move)))) and ((not (JS.getp(move, "category") == "Status"))))) and (not (source.forceSwitchFlag))):
		if source.hasAbility("Ancestry Ritual"):
			battle.heal(JS.div(source.baseMaxhp, 10), source, source, battle.dex.items.get_("lifeorb"))
		else:
			battle.damage(JS.div(source.baseMaxhp, 10), source, source, battle.dex.items.get_("lifeorb"))

static func _safetygoggles_onImmunity_7(battle, type = null, pokemon = null):
	if (((((((type == "sandstorm")) or ((type == "deserteddunes")))) or ((type == "hail")))) or ((type == "powder"))):
		return false

static func _utilityumbrella_onStart_8(battle, pokemon = null):
	if not (pokemon.ignoringItem()):
		return null
	if JS.includes(["sunnyday", "raindance", "desolateland", "primordialsea", "stormsurge"], battle.field.effectiveWeather()):
		battle.runEvent("WeatherChange", pokemon, pokemon, battle.effect)

static func _utilityumbrella_onUpdate_9(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "inactive"))):
		return null
	JS.setp(battle.effectState, "inactive", false)
	if JS.includes(["sunnyday", "raindance", "desolateland", "primordialsea", "stormsurge"], battle.field.effectiveWeather()):
		battle.runEvent("WeatherChange", pokemon, pokemon, battle.effect)

static func _utilityumbrella_onEnd_10(battle, pokemon = null):
	if JS.includes(["sunnyday", "raindance", "desolateland", "primordialsea", "stormsurge"], battle.field.effectiveWeather()):
		battle.runEvent("WeatherChange", pokemon, pokemon, battle.effect)
	JS.setp(battle.effectState, "inactive", true)

