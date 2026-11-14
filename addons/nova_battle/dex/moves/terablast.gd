extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (terablast).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if JS.seq(pokemon.terastallized, "Stellar"):
		return 100
	return JS.getp(move, "basePower")

func on_prepare_hit(battle, target = null, source = null, move = null):
	if source.terastallized:
		battle.attrLastMove(("[anim] Tera Blast " + source.teraType))

func on_modify_type(battle, move = null, pokemon = null, target = null):
	if pokemon.terastallized:
		JS.setp(move, "type", pokemon.teraType)

func on_modify_move(battle, move = null, pokemon = null):
	if ((pokemon.terastallized) and ((pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)))):
		JS.setp(move, "category", "Physical")
	if JS.seq(pokemon.terastallized, "Stellar"):
		JS.setp(move, "self", {"boosts": {"atk": -1, "spa": -1}})

