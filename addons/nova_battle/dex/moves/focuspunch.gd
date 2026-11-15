extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (focuspunch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func priority_charge_callback(battle, pokemon = null):
	pokemon.addVolatile("focuspunch")

func before_move_callback(battle, pokemon = null):
	if JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, "focuspunch")) else JS.getp(JS.getp(pokemon.volatiles, "focuspunch"), "lostFocus"))):
		battle.add("cant", pokemon, "Focus Punch", "Focus Punch")
		return true

func condition__on_start(battle, pokemon = null):
	battle.add("-singleturn", pokemon, "move: Focus Punch")

func condition__on_hit(battle, pokemon = null, source = null, move = null):
	if (not (JS.getp(move, "category") == "Status")):
		JS.setp(battle.effectState, "lostFocus", true)

func condition__on_try_add_volatile(battle, status = null, pokemon = null):
	if JS.seq(JS.getp(status, "id"), "flinch"):
		return JS.NULL

