extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mistyterrain).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

func condition__on_set_status(battle, status = null, target = null, source = null, effect = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if ((JS.truthy(effect)) and (((JS.getp((effect), "status")) or (JS.seq(JS.getp(effect, "id"), "yawn"))))):
		battle.add("-activate", target, "move: Misty Terrain")
	return false

func condition__on_try_add_volatile(battle, status = null, target = null, source = null, effect = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.seq(JS.getp(status, "id"), "confusion"):
		if (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))):
			battle.add("-activate", target, "move: Misty Terrain")
		return JS.NULL

func condition__on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((((JS.getp(move, "type") == "Dragon")) and (defender.isGrounded()))) and (not (JS.truthy(defender.isSemiInvulnerable())))):
		battle.debug("misty terrain weaken")
		return battle.chainModify(0.5)

func condition__on_field_start(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Misty Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Misty Terrain")

func condition__on_field_end(battle):
	battle.add("-fieldend", "Misty Terrain")

