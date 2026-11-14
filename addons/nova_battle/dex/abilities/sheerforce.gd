extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sheerforce).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, pokemon = null):
	if ((JS.truthy(JS.getp(move, "secondaries"))) and (not (JS.getp(move, "hasSheerForceBoost")))):
		JS.del(move, "secondaries")
		JS.del(move, "self")
		if JS.seq(JS.getp(move, "id"), "clangoroussoulblaze"):
			JS.del(move, "selfBoost")
		JS.setp(move, "hasSheerForce", true)

func on_base_power(battle, basePower = null, pokemon = null, target = null, move = null):
	if ((JS.getp(move, "hasSheerForce")) or (JS.getp(move, "hasSheerForceBoost"))):
		return battle.chainModify([5325, 4096])

