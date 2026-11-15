extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (conversion2).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	if not (JS.truthy(target.lastMoveUsed)):
		return false
	var possibleTypes = []
	var attackType = JS.getp(target.lastMoveUsed, "type")
	var _it1 = battle.dex.types.names()
	var _i2 = 0
	while _i2 < _it1.size():
		var typeName = _it1[_i2]
		_i2 += 1
		if source.hasType(typeName):
			continue
		var typeCheck = JS.getp(JS.getp(battle.dex.types.get_(typeName), "damageTaken"), attackType)
		if ((JS.seq(typeCheck, 2)) or (JS.seq(typeCheck, 3))):
			possibleTypes.append(typeName)
	if not (JS.truthy(possibleTypes.size())):
		return false
	var randomType = battle.sample(possibleTypes)
	if not (source.setType(randomType)):
		return false
	battle.add("-start", source, "typechange", randomType)

