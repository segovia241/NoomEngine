extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (protean).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, source = null, target = null, move = null):
	if JS.truthy(JS.getp(battle.effectState, "protean")):
		return null
	if ((((((JS.getp(move, "hasBounced")) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))) or ((JS.getp(move, "sourceEffect") == "snatch")))) or (JS.getp(move, "callsMove"))):
		return null
	var type = JS.getp(move, "type")
	if ((((type) and ((not (type == "???"))))) and ((not JS.seq(JS.join(source.getTypes()), type)))):
		if not (source.setType(type)):
			return null
		JS.setp(battle.effectState, "protean", true)
		battle.add("-start", source, "typechange", type, "[from] ability: Protean")

