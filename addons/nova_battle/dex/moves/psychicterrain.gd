extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (psychicterrain).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

func condition__on_try_hit(battle, target = null, source = null, effect = null):
	if ((JS.truthy(effect)) and ((((JS.to_num(JS.getp(effect, "priority")) <= 0.1)) or ((JS.getp(effect, "target") == "self"))))):
		return null
	if ((JS.truthy(target.isSemiInvulnerable())) or (target.isAlly(source))):
		return null
	if not (target.isGrounded()):
		var baseMove = battle.dex.moves.get_(JS.getp(effect, "id"))
		if (JS.to_num(JS.getp(baseMove, "priority")) > 0):
			battle.hint("Psychic Terrain doesn't affect airborne Pokémon.")
		return null
	battle.add("-activate", target, "move: Psychic Terrain")
	return JS.NULL

func condition__on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((((JS.getp(move, "type") == "Psychic")) and (attacker.isGrounded()))) and (not (JS.truthy(attacker.isSemiInvulnerable())))):
		battle.debug("psychic terrain boost")
		return battle.chainModify([5325, 4096])

func condition__on_field_start(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Psychic Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Psychic Terrain")

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Psychic Terrain")

