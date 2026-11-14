extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (destinybond).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, pokemon = null):
	return (not pokemon.removeVolatile("destinybond"))

func condition__on_start(battle, pokemon = null):
	battle.add("-singlemove", pokemon, "Destiny Bond")

func condition__on_faint(battle, target = null, source = null, effect = null):
	if ((((not (JS.truthy((null if JS.nullish(source) else source.hp)))) or (not (JS.truthy(effect))))) or (target.isAlly(source))):
		return null
	if (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(JS.getp(effect, "flags"), "futuremove"))))):
		if JS.truthy(JS.getp(source.volatiles, "dynamax")):
			battle.add("-hint", "Dynamaxed Pokémon are immune to Destiny Bond.")
			return null
		battle.add("-activate", target, "move: Destiny Bond")
		source.faint()

func condition__on_before_move(battle, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "id"), "destinybond"):
		return null
	battle.debug("removing Destiny Bond before attack")
	pokemon.removeVolatile("destinybond")

func condition__on_move_aborted(battle, pokemon = null, target = null, move = null):
	pokemon.removeVolatile("destinybond")

