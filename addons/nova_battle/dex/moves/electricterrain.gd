extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (electricterrain).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

func condition__on_set_status(battle, status = null, target = null, source = null, effect = null):
	if ((((JS.seq(JS.getp(status, "id"), "slp")) and (target.isGrounded()))) and (not (JS.truthy(target.isSemiInvulnerable())))):
		if ((JS.seq(JS.getp(effect, "id"), "yawn")) or ((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))))):
			battle.add("-activate", target, "move: Electric Terrain")
		return false

func condition__on_try_add_volatile(battle, status = null, target = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.seq(JS.getp(status, "id"), "yawn"):
		battle.add("-activate", target, "move: Electric Terrain")
		return JS.NULL

func condition__on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((((JS.getp(move, "type") == "Electric")) and (attacker.isGrounded()))) and (not (JS.truthy(attacker.isSemiInvulnerable())))):
		battle.debug("electric terrain boost")
		return battle.chainModify([5325, 4096])

func condition__on_field_start(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Electric Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Electric Terrain")

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Electric Terrain")

