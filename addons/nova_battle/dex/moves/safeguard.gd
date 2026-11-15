extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (safeguard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, target = null, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Safeguard")
		return 7
	return 5

func condition__on_set_status(battle, status = null, target = null, source = null, effect = null):
	if ((not (JS.truthy(effect))) or (not (source))):
		return null
	if JS.seq(JS.getp(effect, "id"), "yawn"):
		return null
	if (((((JS.getp(effect, "effectType") == "Move")) and (JS.getp(effect, "infiltrates")))) and (not (target.isAlly(source)))):
		return null
	if (not JS.seq(target, source)):
		battle.debug("interrupting setStatus")
		if ((JS.seq(JS.getp(effect, "id"), "synchronize")) or ((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))))):
			battle.add("-activate", target, "move: Safeguard")
		return JS.NULL

func condition__on_try_add_volatile(battle, status = null, target = null, source = null, effect = null):
	if ((not (JS.truthy(effect))) or (not (source))):
		return null
	if (((((JS.getp(effect, "effectType") == "Move")) and (JS.getp(effect, "infiltrates")))) and (not (target.isAlly(source)))):
		return null
	if ((((JS.seq(JS.getp(status, "id"), "confusion")) or (JS.seq(JS.getp(status, "id"), "yawn")))) and ((not JS.seq(target, source)))):
		if (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))):
			battle.add("-activate", target, "move: Safeguard")
		return JS.NULL

func condition__on_side_start(battle, side = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-sidestart", side, "Safeguard", "[persistent]")
	else:
		battle.add("-sidestart", side, "Safeguard")

func condition__on_side_end(battle, side = null):
	battle.add("-sideend", side, "Safeguard")

