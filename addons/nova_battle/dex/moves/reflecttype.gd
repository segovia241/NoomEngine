extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (reflecttype).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	if ((source.species) and (((JS.seq(JS.getp(source.species, "num"), 493)) or (JS.seq(JS.getp(source.species, "num"), 773))))):
		return false
	if source.terastallized:
		return false
	var oldApparentType = source.apparentType
	var _f1 = func(type = null):
		return (not (type == "???"))
	var newBaseTypes = JS.filter(target.getTypes(true), _f1)
	if not (JS.truthy(newBaseTypes.size())):
		if target.addedType:
			newBaseTypes = ["Normal"]
		else:
			return false
	battle.add("-start", source, "typechange", "[from] move: Reflect Type", ("[of] " + JS.string(target)))
	source.setType(newBaseTypes)
	source.addedType = target.addedType
	source.knownType = ((target.isAlly(source)) and (target.knownType))
	if not (source.knownType):
		source.apparentType = oldApparentType

