extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (punchingglove).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "punch")):
		battle.debug("Punching Glove boost")
		return battle.chainModify([4506, 4096])

func on_modify_move(battle, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "punch")):
		JS.del(JS.getp(move, "flags"), "contact")

