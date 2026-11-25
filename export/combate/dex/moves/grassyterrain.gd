extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (grassyterrain).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

func condition__on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	var weakenedMoves = ["earthquake", "bulldoze", "magnitude"]
	if ((((JS.includes(weakenedMoves, JS.getp(move, "id"))) and (defender.isGrounded()))) and (not (JS.truthy(defender.isSemiInvulnerable())))):
		battle.debug("move weakened by grassy terrain")
		return battle.chainModify(0.5)
	if (((JS.getp(move, "type") == "Grass")) and (attacker.isGrounded())):
		battle.debug("grassy terrain boost")
		return battle.chainModify([5325, 4096])

func condition__on_field_start(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Grassy Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Grassy Terrain")

func condition__on_residual(battle, pokemon = null):
	if ((pokemon.isGrounded()) and (not (JS.truthy(pokemon.isSemiInvulnerable())))):
		battle.heal(JS.div(pokemon.baseMaxhp, 16), pokemon, pokemon)
	else:
		battle.debug("Pokemon semi-invuln or not grounded; Grassy Terrain skipped")

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Grassy Terrain")

