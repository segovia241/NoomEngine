extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (shellsidearm).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, target = null, source = null, move = null):
	if not (source.isAlly(target)):
		battle.attrLastMove(("[anim] Shell Side Arm " + JS.getp(move, "category")))

func on_modify_move(battle, move = null, pokemon = null, target = null):
	if not (target):
		return null
	var atk = pokemon.getStat("atk", false, true)
	var spa = pokemon.getStat("spa", false, true)
	var def = target.getStat("def", false, true)
	var spd = target.getStat("spd", false, true)
	var physical = JS.floor_(JS.div(JS.floor_(JS.div(JS.floor_(((JS.floor_((JS.div((2 * pokemon.level), 5) + 2)) * 90) * atk)), def)), 50))
	var special = JS.floor_(JS.div(JS.floor_(JS.div(JS.floor_(((JS.floor_((JS.div((2 * pokemon.level), 5) + 2)) * 90) * spa)), spd)), 50))
	if (((physical > special)) or (((JS.seq(physical, special)) and (battle.randomChance(1, 2))))):
		JS.setp(move, "category", "Physical")
		JS.setp(JS.getp(move, "flags"), "contact", 1)

func on_hit(battle, target = null, source = null, move = null):
	if not (source.isAlly(target)):
		battle.hint((JS.getp(move, "category") + " Shell Side Arm"))

func on_after_sub_damage(battle, damage = null, target = null, source = null, move = null):
	if not (source.isAlly(target)):
		battle.hint((JS.getp(move, "category") + " Shell Side Arm"))

