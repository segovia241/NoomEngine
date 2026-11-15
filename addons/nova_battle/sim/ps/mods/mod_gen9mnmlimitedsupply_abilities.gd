class_name PSModGen9mnmlimitedsupplyAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9mnmlimitedsupply/abilities.ts.

static var Abilities: Dictionary = {
	"brassbond": {"onPrepareHit": JSFunction.new(PSModGen9mnmlimitedsupplyAbilities._brassbond_onPrepareHit_1, true), "onSourceModifySecondaries": JSFunction.new(PSModGen9mnmlimitedsupplyAbilities._brassbond_onSourceModifySecondaries_2, true), "flags": {}, "name": "Brass Bond", "num": -1, "desc": "Parental Bond clone"},
	"protean": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen9mnmlimitedsupplyAbilities._protean_onPrepareHit_3, true), "rating": 4.5},
	"sandforce": {"inherit": true, "onStart": JSFunction.new(PSModGen9mnmlimitedsupplyAbilities._sandforce_onStart_4, true), "desc": "If Sandstorm is active, this Pokemon's Ground-, Rock-, and Steel-type attacks have their power multiplied by 1.3. This Pokemon takes no damage from Sandstorm. If this Pokemon is a Rhyperior, it will summon Sandstorm on switch-in."},
}

static func _brassbond_onPrepareHit_1(battle, source = null, target = null, move = null):
	if (((((((((((((((JS.getp(move, "category") == "Status")) or (JS.truthy(JS.getp(move, "multihit"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "noparentalbond"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "charge"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))) or (JS.getp(move, "spreadHit")))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return null
	JS.setp(move, "multihit", 2)
	JS.setp(move, "multihitType", "parentalbond")

static func _brassbond_onSourceModifySecondaries_2(battle, secondaries = null, target = null, source = null, move = null):
	if ((((JS.seq(JS.getp(move, "multihitType"), "parentalbond")) and (JS.seq(JS.getp(move, "id"), "secretpower")))) and ((JS.to_num(JS.getp(move, "hit")) < 2))):
		var _f1 = func(effect = null):
			return JS.seq(JS.getp(effect, "volatileStatus"), "flinch")
		return JS.filter(secondaries, _f1)

static func _protean_onPrepareHit_3(battle, source = null, target = null, move = null):
	if ((((((JS.getp(move, "hasBounced")) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))) or ((JS.getp(move, "sourceEffect") == "snatch")))) or (JS.getp(move, "callsMove"))):
		return null
	var type = JS.getp(move, "type")
	if ((((type) and ((not (type == "???"))))) and ((not JS.seq(JS.join(source.getTypes()), type)))):
		if not (source.setType(type)):
			return null
		battle.add("-start", source, "typechange", type, "[from] ability: Protean")

static func _sandforce_onStart_4(battle, pokemon = null):
	if (((JS.getp(pokemon.species, "name") == "Rhyperior")) or ((JS.getp(pokemon.baseSpecies, "name") == "Hippowdon"))):
		battle.field.setWeather("sandstorm")

