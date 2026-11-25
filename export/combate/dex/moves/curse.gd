extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (curse).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, source = null, target = null):
	if not (source.hasType("Ghost")):
		JS.setp(move, "target", "self")
	elif ((not (target)) or (source.isAlly(target))):
		JS.setp(move, "target", "randomNormal")

func on_try_hit(battle, target = null, source = null, move = null):
	if not (source.hasType("Ghost")):
		JS.del(move, "volatileStatus")
		JS.del(move, "onHit")
		JS.setp(move, "self", {"boosts": {"spe": -1, "atk": 1, "def": 1}})
	elif ((JS.getp(move, "volatileStatus")) and (JS.truthy(JS.getp(target.volatiles, "curse")))):
		return false

func on_hit(battle, target = null, source = null):
	battle.directDamage(JS.div(source.maxhp, 2), source, source)

func condition__on_start(battle, pokemon = null, source = null):
	battle.add("-start", pokemon, "Curse", ("[of] " + JS.string(source)))

func condition__on_residual(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 4))

