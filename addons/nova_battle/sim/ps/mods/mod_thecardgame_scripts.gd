class_name PSModThecardgameScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/thecardgame/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"inherit": "gen9",
	"init": JSFunction.new(PSModThecardgameScripts._Scripts_init_1, true),
	"pokemon": {"hasType": JSFunction.new(PSModThecardgameScripts._pokemon_hasType_2, true), "runImmunity": JSFunction.new(PSModThecardgameScripts._pokemon_runImmunity_3, true)},
}

static func _Scripts_init_1(this_):
	for _k1 in JS.keys(JS.getp(this_.data, "Pokedex")):
		var id = _k1
		if JS.getp(this_.species.get_(id), "isCosmeticForme"):
			continue
		var _f2 = func(type = null):
			return (JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(type, JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark"))
		var types = JS.array_from(JSSet.new(JS.map(JS.getp(JS.getp(JS.getp(this_.data, "Pokedex"), id), "types"), _f2)))
		JS.setp(this_.modData("Pokedex", id), "types", types)
	for _k3 in JS.keys(JS.getp(this_.data, "Moves")):
		var id_2 = _k3
		var move = JS.getp(JS.getp(this_.data, "Moves"), id_2)
		var type_2 = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.getp(move, "type"), JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
		JS.setp(this_.modData("Moves", id_2), "type", type_2)
	for _k4 in JS.keys(JS.getp(this_.data, "Items")):
		var id_3 = _k4
		var item = JS.getp(JS.getp(this_.data, "Items"), id_3)
		if JS.getp(item, "onPlate"):
			var type_3 = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.getp(item, "onPlate"), JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
			JS.setp(this_.modData("Items", id_3), "onPlate", type_3)
		if JS.getp(item, "onDrive"):
			var type_4 = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.getp(item, "onDrive"), JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
			JS.setp(this_.modData("Items", id_3), "onDrive", type_4)
		if JS.getp(item, "onMemory"):
			var type_5 = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.getp(item, "onMemory"), JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
			JS.setp(this_.modData("Items", id_3), "onMemory", type_5)
		if JS.getp(item, "zMoveType"):
			var type_6 = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.getp(item, "zMoveType"), JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
			JS.setp(this_.modData("Items", id_3), "zMoveType", type_6)
		if JS.truthy(JS.getp(item, "naturalGift")):
			var type_7 = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.getp(JS.getp(item, "naturalGift"), "type"), JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
			var overriddenBerries = ["chartiberry", "cobaberry", "kasibberry", "kebiaberry", "roseliberry", "shucaberry", "tangaberry", "yacheberry"]
			if JS.includes(overriddenBerries, id_3):
				JS.setp(this_.modData("Items", id_3), "naturalGift", JS.merge([JS.getp(item, "naturalGift"), {"type": type_7}]))
			else:
				JS.setp(JS.getp(this_.modData("Items", id_3), "naturalGift"), "type", type_7)

static func _pokemon_hasType_2(this_, type = null):
	var thisTypes = this_.getTypes()
	if (JS.type_of(type) == "string"):
		return JS.includes(thisTypes, JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(type, JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark"))
	var _it1 = type
	var _i2 = 0
	while _i2 < _it1.size():
		var typeName = _it1[_i2]
		_i2 += 1
		if JS.includes(thisTypes, JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(typeName, JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")):
			return true
	return false

static func _pokemon_runImmunity_3(this_, source = null, message = null):
	if not (JS.truthy(source)):
		return true
	var type = (JS.getp(source, "type") if (not (JS.type_of(source) == "string")) else source)
	if (not (JS.type_of(source) == "string")):
		if ((JS.truthy(JS.getp(source, "ignoreImmunity"))) and (((JS.seq(JS.getp(source, "ignoreImmunity"), true)) or (JS.getp(JS.getp(source, "ignoreImmunity"), type))))):
			return true
	if ((not (type)) or ((type == "???"))):
		return true
	if not (this_.battle.dex.types.isName(type)):
		JS.throw_error(JS.error(("Use runStatusImmunity for " + type), "Error"))
		return null
	var negateImmunity = (not JS.truthy(this_.battle.runEvent("NegateImmunity", this_, type)))
	var notImmune = (this_.isGrounded(negateImmunity) if (type == "Fighting") else ((negateImmunity) or (this_.battle.dex.getImmunity(type, this_))))
	if notImmune:
		return true
	if not (message):
		return false
	if JS.is_null(notImmune):
		this_.battle.add("-immune", this_, "[from] ability: Levitate")
	else:
		this_.battle.add("-immune", this_)
	return false

