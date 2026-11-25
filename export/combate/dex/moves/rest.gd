extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (rest).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	if ((JS.seq(source.status, "slp")) or (source.hasAbility("comatose"))):
		return false
	if JS.seq(source.hp, source.maxhp):
		battle.add("-fail", source, "heal")
		return JS.NULL
	if source.hasAbility("insomnia"):
		battle.add("-fail", source, "[from] ability: Insomnia", ("[of] " + JS.string(source)))
		return JS.NULL
	if source.hasAbility("vitalspirit"):
		battle.add("-fail", source, "[from] ability: Vital Spirit", ("[of] " + JS.string(source)))
		return JS.NULL

func on_hit(battle, target = null, source = null, move = null):
	var result = target.setStatus("slp", source, move)
	if not (result):
		return result
	JS.setp(target.statusState, "time", 3)
	JS.setp(target.statusState, "startTime", 3)
	battle.heal(target.maxhp)

